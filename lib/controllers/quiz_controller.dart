import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/quiz.dart';
import '../models/skill.dart';
import '../repositories/quiz_repository.dart';
import '../services/firestore_rest_client.dart';

/// State for the quiz: the question bank, the player's results, and the
/// CRUD actions (through the REST API in [QuizRepository]).
class QuizController extends ChangeNotifier {
  QuizController({QuizRepository? repository}) : _repo = repository ?? QuizRepository();

  final QuizRepository _repo;
  static const _uuid = Uuid();
  static const questionsPerQuiz = 10;
  static const noteMaxLength = 300;

  String? _uid;
  bool _online = true;
  bool _disposed = false;

  List<QuizQuestion> _questions = const [];
  List<QuizResult> _results = const [];
  DataSource? _questionsSource;
  DataSource? _resultsSource;
  bool _loading = false;
  String? _error;
  final Set<String> _busyIds = {};

  List<QuizQuestion> get questions => _questions;
  List<QuizResult> get results => _results;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get showingSavedCopy => _questionsSource == DataSource.cache || _resultsSource == DataSource.cache;
  bool isBusy(String id) => _busyIds.contains(id);
  int get pendingCount => _results.where((r) => r.pending).length;

  int countFor(QuizTopic topic) =>
      topic == QuizTopic.mixed ? _questions.length : _questions.where((q) => q.topic == topic).length;

  /// Best score (percent) for a topic, or null if never taken.
  int? bestFor(QuizTopic topic) {
    final list = _results.where((r) => r.topic == topic);
    return list.isEmpty ? null : list.map((r) => r.percent).reduce(max);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Called by Provider when the login changes.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _questions = const [];
    _results = const [];
    _error = null;
    if (uid != null) Future.microtask(load);
  }

  /// Called by Provider when the connection changes. When the phone comes
  /// back online, queued results are uploaded and the data is refreshed.
  void setOnline(bool online) {
    final cameBack = online && !_online;
    _online = online;
    if (cameBack && _uid != null) Future.microtask(load);
  }

  /// READ: questions and results (also uploads anything queued first).
  Future<void> load() async {
    final uid = _uid;
    if (uid == null || _loading) return;
    _loading = true;
    _error = null;
    _notify();
    try {
      await _repo.uploadQueued(uid);
      final (questions, qSource) = await _repo.fetchQuestions();
      final (results, rSource) = await _repo.fetchResults(uid);
      if (uid != _uid) return; // logged out meanwhile
      _questions = questions;
      _questionsSource = qSource;
      _results = results;
      _resultsSource = rSource;
    } on ApiException catch (e) {
      _error = e.kind == ApiErrorKind.offline
          ? "You're offline and the quiz has not been downloaded yet. Connect once to download it."
          : e.message;
    } finally {
      _loading = false;
      _notify();
    }
  }

  /// Picks the questions for one attempt, in random order.
  List<QuizQuestion> buildQuiz(QuizTopic topic) {
    final pool = topic == QuizTopic.mixed ? [..._questions] : _questions.where((q) => q.topic == topic).toList();
    pool.shuffle();
    return pool.take(questionsPerQuiz).toList();
  }

  /// CREATE (POST) the result of a finished quiz.
  /// Returns null when saved on the server, or a message when it was only
  /// saved on the phone or could not be saved.
  Future<String?> saveResult(QuizTopic topic, int score, int total) async {
    final uid = _uid;
    if (uid == null) return 'Please log in again.';
    final result = QuizResult(id: _uuid.v4(), topic: topic, score: score, total: total, takenAt: DateTime.now());
    try {
      final saved = await _repo.addResult(uid, result);
      _results = [saved, ..._results];
      if (!saved.pending) await _repo.saveResultsCache(uid, _results);
      _notify();
      return saved.pending ? "You're offline. Your score is saved on this phone and will upload later." : null;
    } on ApiException catch (e) {
      return 'Score not saved: ${e.message}';
    }
  }

  /// UPDATE (PATCH) the note on a result. Returns an error message or null.
  Future<String?> updateNote(QuizResult result, String note) async {
    final uid = _uid;
    if (uid == null) return 'Please log in again.';
    final clean = note.trim();
    if (clean.length > noteMaxLength) return 'The note must be $noteMaxLength characters or less.';
    _busyIds.add(result.id);
    _notify();
    try {
      final saved = await _repo.updateNote(uid, result, clean);
      _results = [for (final r in _results) r.id == result.id ? saved.copyWith(pending: result.pending) : r];
      await _repo.saveResultsCache(uid, _results);
      return null;
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.conflict || e.kind == ApiErrorKind.notFound) await load();
      return e.isTemporary ? "You're offline. Notes can be changed when you're back online." : e.message;
    } finally {
      _busyIds.remove(result.id);
      _notify();
    }
  }

  /// DELETE a result. Returns an error message or null.
  Future<String?> deleteResult(QuizResult result) async {
    final uid = _uid;
    if (uid == null) return 'Please log in again.';
    _busyIds.add(result.id);
    _notify();
    try {
      await _repo.deleteResult(uid, result);
      _results = _results.where((r) => r.id != result.id).toList();
      await _repo.saveResultsCache(uid, _results);
      return null;
    } on ApiException catch (e) {
      return e.isTemporary ? "You're offline. Results can be deleted when you're back online." : e.message;
    } finally {
      _busyIds.remove(result.id);
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

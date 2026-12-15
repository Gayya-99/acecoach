import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz.dart';
import '../services/firestore_paths.dart';
import '../services/firestore_rest_client.dart';

/// Where data came from, so the screen can say "saved copy" when offline.
enum DataSource { server, cache }

/// Quiz data through the Firestore REST API, with a copy on the phone.
///
/// * Questions and results are saved on the phone after each successful
///   GET, so the quiz still works offline.
/// * A result finished offline is put in a queue on the phone and sent
///   (POST) when the connection is back.
class QuizRepository {
  QuizRepository({FirestoreRestClient? api}) : _api = api ?? FirestoreRestClient();

  final FirestoreRestClient _api;

  static const _questionsKey = 'quiz_questions_cache';
  static String _resultsKey(String uid) => 'quiz_results_cache_$uid';
  static String _queueKey(String uid) => 'quiz_results_queue_$uid';

  // ---------------- Questions (READ) ----------------

  /// GET the question bank; falls back to the saved copy when offline.
  Future<(List<QuizQuestion>, DataSource)> fetchQuestions() async {
    try {
      final docs = await _api.list(FirestorePaths.quizQuestions);
      final questions = [for (final d in docs) QuizQuestion.fromMap(d.id, d.fields)].where((q) => q.isValid).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_questionsKey, jsonEncode([for (final q in questions) q.toJson()]));
      return (questions, DataSource.server);
    } on ApiException catch (e) {
      final cached = await _cachedQuestions();
      if (cached.isNotEmpty && e.isTemporary) return (cached, DataSource.cache);
      rethrow;
    }
  }

  Future<List<QuizQuestion>> _cachedQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_questionsKey);
    if (raw == null) return const [];
    try {
      return [for (final j in jsonDecode(raw) as List) QuizQuestion.fromJson(Map<String, dynamic>.from(j as Map))];
    } catch (_) {
      return const []; // a damaged cache is ignored
    }
  }

  // ---------------- Results ----------------

  /// GET the player's results; falls back to the saved copy when offline.
  /// Results still waiting in the queue are added (marked pending).
  Future<(List<QuizResult>, DataSource)> fetchResults(String uid) async {
    final queue = await _queue(uid);
    try {
      final docs = await _api.list(FirestorePaths.quizResults(uid));
      final results = [for (final d in docs) QuizResult.fromFields(d.id, d.fields, updateTime: d.updateTime)];
      await _saveResults(uid, results);
      return (_merge(results, queue), DataSource.server);
    } on ApiException catch (e) {
      if (!e.isTemporary) rethrow;
      return (_merge(await _cachedResults(uid), queue), DataSource.cache);
    }
  }

  /// POST a new result. If the phone is offline it is queued instead.
  /// Returns the saved result (pending = true when only queued).
  Future<QuizResult> addResult(String uid, QuizResult result) async {
    try {
      final doc = await _api.create(FirestorePaths.quizResults(uid), result.id, result.toFields());
      return QuizResult.fromFields(doc.id, doc.fields, updateTime: doc.updateTime);
    } on ApiException catch (e) {
      if (!e.isTemporary) rethrow;
      final queue = await _queue(uid)..add(result.copyWith(pending: true));
      await _saveQueue(uid, queue);
      return result.copyWith(pending: true);
    }
  }

  /// Sends every queued result. Returns how many were uploaded.
  Future<int> uploadQueued(String uid) async {
    final queue = await _queue(uid);
    if (queue.isEmpty) return 0;
    var sent = 0;
    final left = <QuizResult>[];
    for (final r in queue) {
      try {
        await _api.create(FirestorePaths.quizResults(uid), r.id, r.copyWith(pending: false).toFields());
        sent++;
      } on ApiException catch (e) {
        if (e.statusCode == 409) {
          sent++; // already uploaded earlier (same id): nothing to do
        } else if (e.isTemporary) {
          left.add(r); // still offline: keep it for later
        }
        // Any other error (e.g. invalid data) drops the result from the queue.
      }
    }
    await _saveQueue(uid, left);
    return sent;
  }

  /// PATCH only the note. The server refuses it if the result was changed
  /// elsewhere since it was loaded (conflict).
  Future<QuizResult> updateNote(String uid, QuizResult result, String note) async {
    if (result.pending) {
      // Not on the server yet: change it in the queue instead.
      final queue = await _queue(uid);
      final updated = [for (final r in queue) r.id == result.id ? r.copyWith(note: note) : r];
      await _saveQueue(uid, updated);
      return result.copyWith(note: note);
    }
    final doc = await _api.update(
      '${FirestorePaths.quizResults(uid)}/${result.id}',
      {'note': note},
      fieldPaths: const ['note'],
      ifUpdateTime: result.updateTime,
    );
    return QuizResult.fromFields(doc.id, doc.fields, updateTime: doc.updateTime);
  }

  /// DELETE a result (or remove it from the queue if not uploaded yet).
  Future<void> deleteResult(String uid, QuizResult result) async {
    if (result.pending) {
      final queue = await _queue(uid)..removeWhere((r) => r.id == result.id);
      await _saveQueue(uid, queue);
      return;
    }
    try {
      await _api.delete('${FirestorePaths.quizResults(uid)}/${result.id}');
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow; // already gone is fine
    }
  }

  /// Keeps the saved copy in step after a change.
  Future<void> saveResultsCache(String uid, List<QuizResult> all) =>
      _saveResults(uid, all.where((r) => !r.pending).toList());

  // ---------------- Phone storage ----------------

  List<QuizResult> _merge(List<QuizResult> server, List<QuizResult> queue) {
    final ids = {for (final r in server) r.id};
    return [...server, ...queue.where((r) => !ids.contains(r.id))]..sort((a, b) => b.takenAt.compareTo(a.takenAt));
  }

  Future<List<QuizResult>> _read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      return [for (final j in jsonDecode(raw) as List) QuizResult.fromJson(Map<String, dynamic>.from(j as Map))];
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(String key, List<QuizResult> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode([for (final r in list) r.toJson()]));
  }

  Future<List<QuizResult>> _cachedResults(String uid) => _read(_resultsKey(uid));
  Future<void> _saveResults(String uid, List<QuizResult> list) => _write(_resultsKey(uid), list);
  Future<List<QuizResult>> _queue(String uid) => _read(_queueKey(uid));
  Future<void> _saveQueue(String uid, List<QuizResult> list) => _write(_queueKey(uid), list);
}

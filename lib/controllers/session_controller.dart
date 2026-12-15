import 'dart:collection';

import 'package:flutter/material.dart' show DateTimeRange;
import 'package:uuid/uuid.dart';

import '../models/drill.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';
import '../repositories/cached_list.dart';
import '../repositories/session_repository.dart';
import '../utils/date_util.dart';
import 'user_data_controller.dart';

/// Date filter options for the practice log.
enum SessionPeriod {
  week('This week'),
  month('This month'),
  all('All time'),
  custom('Pick dates');

  const SessionPeriod(this.label);
  final String label;
}

/// State and CRUD for the practice log.
class SessionController extends UserDataController<PracticeSession> {
  SessionController({SessionRepository? repository}) : _repo = repository ?? SessionRepository();

  final SessionRepository _repo;
  static const _uuid = Uuid();

  // Ids deleted on screen whose deletion has not come back from Firestore
  // yet. Hiding them at once keeps the swipe-to-delete animation smooth.
  final Set<String> _hiddenIds = {};

  SessionPeriod _period = SessionPeriod.all;
  DateTimeRange? _customRange;
  Skill? _skill;

  @override
  Stream<CachedList<PracticeSession>> watch(String uid) => _repo.watch(uid);

  @override
  String get loadErrorMessage => 'Could not load your practice log. Check your connection.';

  @override
  void onItemsChanged() {
    final ids = {for (final s in items) s.id};
    _hiddenIds.removeWhere((id) => !ids.contains(id));
  }

  SessionPeriod get period => _period;
  Skill? get skill => _skill;
  DateTimeRange? get customRange => _customRange;

  /// The date range of the current period (null = all time).
  DateTimeRange? get activeRange {
    final today = DateUtil.today();
    switch (_period) {
      case SessionPeriod.week:
        final start = DateUtil.weekStart(today);
        return DateTimeRange(start: start, end: start.add(const Duration(days: 6)));
      case SessionPeriod.month:
        return DateTimeRange(
          start: DateTime(today.year, today.month, 1),
          end: DateTime(today.year, today.month + 1, 0),
        );
      case SessionPeriod.custom:
        return _customRange;
      case SessionPeriod.all:
        return null;
    }
  }

  /// Sessions in the selected period and skill, newest first.
  List<PracticeSession> get filtered {
    final range = activeRange;
    final list = items.where((s) {
      if (_hiddenIds.contains(s.id)) return false;
      if (_skill != null && s.skill != _skill) return false;
      if (range != null && (s.sessionDate.isBefore(range.start) || s.sessionDate.isAfter(range.end))) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final byDate = b.sessionDate.compareTo(a.sessionDate);
        return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  /// Filtered sessions grouped by day, newest day first.
  LinkedHashMap<DateTime, List<PracticeSession>> get groupedByDay {
    final map = LinkedHashMap<DateTime, List<PracticeSession>>();
    for (final s in filtered) {
      map.putIfAbsent(s.sessionDate, () => []).add(s);
    }
    return map;
  }

  /// The newest [count] sessions, ignoring the filters (for the dashboard).
  List<PracticeSession> filteredRecent(int count) {
    final list = items.where((s) => !_hiddenIds.contains(s.id)).toList()
      ..sort((a, b) {
        final byDate = b.sessionDate.compareTo(a.sessionDate);
        return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
      });
    return list.take(count).toList();
  }

  int get filteredMinutes => filtered.fold(0, (sum, s) => sum + s.durationMins);

  PracticeSession? byId(String id) {
    for (final s in items) {
      if (s.id == id) return s;
    }
    return null;
  }

  void setPeriod(SessionPeriod period, {DateTimeRange? range}) {
    _period = period;
    if (period == SessionPeriod.custom) _customRange = range;
    notifyListeners();
  }

  void setSkill(Skill? skill) {
    _skill = skill;
    notifyListeners();
  }

  // ---------------- CRUD ----------------

  /// CREATE a session. Shows on screen at once, also offline.
  void add({
    required Skill skill,
    Drill? drill,
    required DateTime date,
    required int minutes,
    required int rating,
    String notes = '',
  }) {
    final now = DateTime.now();
    final session = PracticeSession(
      id: _uuid.v4(),
      skill: skill,
      drillId: drill?.id,
      drillTitle: drill?.title,
      sessionDate: DateUtil.dateOnly(date),
      durationMins: minutes,
      rating: rating,
      notes: notes.trim(),
      version: 1,
      createdAt: now,
      updatedAt: now,
    );
    write(_repo.create(uid!, session), what: 'the session');
  }

  /// UPDATE a session. The version goes up by one; the security rules reject
  /// the change if someone else updated the session first (conflict).
  void update(
    PracticeSession old, {
    required Skill skill,
    Drill? drill,
    required DateTime date,
    required int minutes,
    required int rating,
    String notes = '',
  }) {
    final updated = old.copyWith(
      skill: skill,
      drillId: drill?.id,
      drillTitle: drill?.title,
      clearDrill: drill == null,
      sessionDate: DateUtil.dateOnly(date),
      durationMins: minutes,
      rating: rating,
      notes: notes.trim(),
      version: old.version + 1,
      updatedAt: DateTime.now(),
    );
    write(_repo.update(uid!, updated), what: 'the session');
  }

  /// DELETE a session. Returns it so the screen can offer Undo.
  PracticeSession delete(PracticeSession session) {
    _hiddenIds.add(session.id);
    notifyListeners();
    write(_repo.delete(uid!, session.id), what: 'the deletion');
    return session;
  }

  /// Undo a delete: create the same session again (as a new version 1).
  void restore(PracticeSession session) {
    _hiddenIds.remove(session.id);
    write(_repo.create(uid!, session.copyWith(version: 1, updatedAt: DateTime.now())), what: 'the session');
  }
}

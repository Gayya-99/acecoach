import 'package:uuid/uuid.dart';

import '../models/drill.dart';
import '../models/skill.dart';
import '../models/training_plan.dart';
import '../repositories/cached_list.dart';
import '../repositories/plan_repository.dart';
import '../utils/date_util.dart';
import 'user_data_controller.dart';

/// State and CRUD for weekly training plans.
///
/// A plan runs between two dates and holds drills scheduled on weekdays
/// (Mon–Sun). The player ticks drills off as they are done. Every change
/// raises the plan's version, so the security rules can reject an update
/// made from an older copy (for example on a second device).
class PlanController extends UserDataController<TrainingPlan> {
  PlanController({PlanRepository? repository}) : _repo = repository ?? PlanRepository();

  final PlanRepository _repo;
  static const _uuid = Uuid();

  /// Same limits as firestore.rules.
  static const maxItems = 50;
  static const maxWeeks = 8;

  final Set<String> _hiddenIds = {};

  @override
  Stream<CachedList<TrainingPlan>> watch(String uid) => _repo.watch(uid);

  @override
  String get loadErrorMessage => 'Could not load your training plans. Check your connection.';

  @override
  void onItemsChanged() {
    final ids = {for (final p in items) p.id};
    _hiddenIds.removeWhere((id) => !ids.contains(id));
  }

  List<TrainingPlan> get _visible => items.where((p) => !_hiddenIds.contains(p.id)).toList();

  /// Plans running today.
  List<TrainingPlan> get current {
    final today = DateUtil.today();
    return _visible.where((p) => p.isActiveOn(today)).toList();
  }

  /// Plans that start later, soonest first.
  List<TrainingPlan> get upcoming {
    final today = DateUtil.today();
    return _visible.where((p) => p.startDate.isAfter(today)).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
  }

  /// Plans that have ended, newest first.
  List<TrainingPlan> get finished {
    final today = DateUtil.today();
    return _visible.where((p) => p.endDate.isBefore(today)).toList();
  }

  /// Plans a drill can still be added to.
  List<TrainingPlan> get open => [...current, ...upcoming];

  bool get isEmpty => _visible.isEmpty;

  /// Today's drills from every current plan (for the dashboard).
  List<(TrainingPlan, int)> get todayItems {
    final weekday = DateUtil.today().weekday;
    return [
      for (final p in current)
        for (var i = 0; i < p.items.length; i++)
          if (p.items[i].day == weekday) (p, i),
    ];
  }

  TrainingPlan? byId(String id) {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool isPending(String id) => pendingIds.contains(id);

  // ---------------- CRUD ----------------

  /// CREATE an empty plan. Returns its id so the screen can open it.
  String add({
    required String title,
    required Skill focusSkill,
    required DateTime start,
    required DateTime end,
    String notes = '',
  }) {
    final now = DateTime.now();
    final plan = TrainingPlan(
      id: _uuid.v4(),
      title: title.trim(),
      focusSkill: focusSkill,
      startDate: DateUtil.dateOnly(start),
      endDate: DateUtil.dateOnly(end),
      items: const [],
      notes: notes.trim(),
      version: 1,
      createdAt: now,
      updatedAt: now,
    );
    write(_repo.create(uid!, plan), what: 'the plan');
    return plan.id;
  }

  /// UPDATE the plan details.
  void update(
    TrainingPlan old, {
    required String title,
    required Skill focusSkill,
    required DateTime start,
    required DateTime end,
    String notes = '',
  }) {
    _save(old.copyWith(
      title: title.trim(),
      focusSkill: focusSkill,
      startDate: DateUtil.dateOnly(start),
      endDate: DateUtil.dateOnly(end),
      notes: notes.trim(),
    ));
  }

  /// Adds a drill on a weekday. Returns an error message, or null when added.
  String? addItem(TrainingPlan plan, Drill drill, {required int day, required int minutes}) {
    if (plan.items.length >= maxItems) {
      return 'A plan can hold up to $maxItems drills.';
    }
    if (plan.items.any((i) => i.drillId == drill.id && i.day == day)) {
      return '${drill.title} is already planned for ${PlanItem.dayNames[day - 1]}.';
    }
    final items = [
      ...plan.items,
      PlanItem(drillId: drill.id, drillTitle: drill.title, day: day, minutes: minutes),
    ]..sort((a, b) => a.day.compareTo(b.day));
    _save(plan.copyWith(items: items));
    return null;
  }

  /// Ticks a drill as done or not done.
  void toggleItem(TrainingPlan plan, int index) {
    final items = [...plan.items];
    items[index] = items[index].copyWith(done: !items[index].done);
    _save(plan.copyWith(items: items));
  }

  /// Removes one drill from the plan.
  void removeItem(TrainingPlan plan, int index) {
    final items = [...plan.items]..removeAt(index);
    _save(plan.copyWith(items: items));
  }

  /// Clears all ticks, to repeat the plan.
  void resetProgress(TrainingPlan plan) {
    _save(plan.copyWith(items: [for (final i in plan.items) i.copyWith(done: false)]));
  }

  /// DELETE a plan. Returns it so the screen can offer Undo.
  TrainingPlan delete(TrainingPlan plan) {
    _hiddenIds.add(plan.id);
    notifyListeners();
    write(_repo.delete(uid!, plan.id), what: 'the deletion');
    return plan;
  }

  /// Undo a delete: create the same plan again (as a new version 1).
  void restore(TrainingPlan plan) {
    _hiddenIds.remove(plan.id);
    write(_repo.create(uid!, plan.copyWith(version: 1, updatedAt: DateTime.now())), what: 'the plan');
  }

  /// Every update goes through here: version + 1 for conflict detection.
  void _save(TrainingPlan changed) {
    final next = changed.copyWith(version: changed.version + 1, updatedAt: DateTime.now());
    write(_repo.update(uid!, next), what: 'the plan');
  }
}

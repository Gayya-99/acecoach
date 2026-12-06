import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/date_util.dart';
import 'skill.dart';

/// One drill scheduled in a training plan.
class PlanItem {
  const PlanItem({
    required this.drillId,
    required this.drillTitle,
    required this.day,
    required this.minutes,
    this.done = false,
  });

  final String drillId;
  final String drillTitle;
  final int day; // 1 = Monday … 7 = Sunday
  final int minutes;
  final bool done;

  static const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String get dayName => dayNames[day - 1];

  Map<String, dynamic> toMap() =>
      {'drillId': drillId, 'drillTitle': drillTitle, 'day': day, 'minutes': minutes, 'done': done};

  factory PlanItem.fromMap(Map<String, dynamic> m) => PlanItem(
        drillId: m['drillId'] as String,
        drillTitle: m['drillTitle'] as String? ?? '',
        day: (m['day'] as num).toInt(),
        minutes: (m['minutes'] as num).toInt(),
        done: m['done'] as bool? ?? false,
      );

  PlanItem copyWith({int? day, int? minutes, bool? done}) => PlanItem(
        drillId: drillId,
        drillTitle: drillTitle,
        day: day ?? this.day,
        minutes: minutes ?? this.minutes,
        done: done ?? this.done,
      );
}

/// A weekly training plan made by the player from library drills.
class TrainingPlan {
  const TrainingPlan({
    required this.id,
    required this.title,
    required this.focusSkill,
    required this.startDate,
    required this.endDate,
    required this.items,
    this.notes = '',
    this.version = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final Skill focusSkill;
  final DateTime startDate;
  final DateTime endDate;
  final List<PlanItem> items;
  final String notes;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get doneCount => items.where((i) => i.done).length;
  double get progress => items.isEmpty ? 0 : doneCount / items.length;
  int get totalMinutes => items.fold(0, (sum, i) => sum + i.minutes);

  bool isActiveOn(DateTime day) {
    final d = DateUtil.dateOnly(day);
    return !d.isBefore(startDate) && !d.isAfter(endDate);
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'focusSkill': focusSkill.name,
        'startDate': DateUtil.toKey(startDate),
        'endDate': DateUtil.toKey(endDate),
        'items': items.map((i) => i.toMap()).toList(),
        'notes': notes,
        'version': version,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory TrainingPlan.fromMap(String id, Map<String, dynamic> data) => TrainingPlan(
        id: id,
        title: data['title'] as String? ?? '',
        focusSkill: Skill.fromName(data['focusSkill'] as String?),
        startDate: DateUtil.fromKey(data['startDate'] as String),
        endDate: DateUtil.fromKey(data['endDate'] as String),
        items: (data['items'] as List? ?? const [])
            .map((m) => PlanItem.fromMap(Map<String, dynamic>.from(m as Map)))
            .toList(),
        notes: data['notes'] as String? ?? '',
        version: (data['version'] as num?)?.toInt() ?? 1,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  TrainingPlan copyWith({
    String? title,
    Skill? focusSkill,
    DateTime? startDate,
    DateTime? endDate,
    List<PlanItem>? items,
    String? notes,
    int? version,
    DateTime? updatedAt,
  }) =>
      TrainingPlan(
        id: id,
        title: title ?? this.title,
        focusSkill: focusSkill ?? this.focusSkill,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        items: items ?? this.items,
        notes: notes ?? this.notes,
        version: version ?? this.version,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

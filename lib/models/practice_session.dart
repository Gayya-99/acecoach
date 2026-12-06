import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/date_util.dart';
import 'skill.dart';

/// One practice session in the player's practice log.
///
/// [version] goes up by 1 on every update. The Firestore security rules only
/// accept an update whose version is exactly one more than the stored one,
/// so an old edit queued offline cannot overwrite a newer one (conflict).
class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.skill,
    required this.sessionDate,
    required this.durationMins,
    required this.rating,
    this.drillId,
    this.drillTitle,
    this.notes = '',
    this.version = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final Skill skill;
  final String? drillId;
  final String? drillTitle; // copied from the drill so it shows offline
  final DateTime sessionDate;
  final int durationMins;
  final int rating; // 1–5
  final String notes;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
        'skill': skill.name,
        'drillId': drillId,
        'drillTitle': drillTitle,
        'sessionDate': DateUtil.toKey(sessionDate),
        'durationMins': durationMins,
        'rating': rating,
        'notes': notes,
        'version': version,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory PracticeSession.fromMap(String id, Map<String, dynamic> data) => PracticeSession(
        id: id,
        skill: Skill.fromName(data['skill'] as String?),
        drillId: data['drillId'] as String?,
        drillTitle: data['drillTitle'] as String?,
        sessionDate: DateUtil.fromKey(data['sessionDate'] as String),
        durationMins: (data['durationMins'] as num).toInt(),
        rating: (data['rating'] as num).toInt(),
        notes: data['notes'] as String? ?? '',
        version: (data['version'] as num?)?.toInt() ?? 1,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  PracticeSession copyWith({
    Skill? skill,
    String? drillId,
    String? drillTitle,
    bool clearDrill = false,
    DateTime? sessionDate,
    int? durationMins,
    int? rating,
    String? notes,
    int? version,
    DateTime? updatedAt,
  }) =>
      PracticeSession(
        id: id,
        skill: skill ?? this.skill,
        drillId: clearDrill ? null : (drillId ?? this.drillId),
        drillTitle: clearDrill ? null : (drillTitle ?? this.drillTitle),
        sessionDate: sessionDate ?? this.sessionDate,
        durationMins: durationMins ?? this.durationMins,
        rating: rating ?? this.rating,
        notes: notes ?? this.notes,
        version: version ?? this.version,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

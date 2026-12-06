import 'skill.dart';

/// A drill from the learning library. Drills are read-only in the app;
/// they are uploaded to Firestore by the content script in tools/seed.
class Drill {
  const Drill({
    required this.id,
    required this.title,
    required this.skill,
    required this.level,
    required this.durationMins,
    required this.description,
    required this.steps,
    required this.tips,
    required this.equipment,
  });

  final String id;
  final String title;
  final Skill skill;
  final Level level;
  final int durationMins;
  final String description;
  final List<String> steps;
  final List<String> tips;
  final String equipment;

  factory Drill.fromMap(String id, Map<String, dynamic> data) => Drill(
        id: id,
        title: data['title'] as String? ?? '',
        skill: Skill.fromName(data['skill'] as String?),
        level: Level.fromName(data['level'] as String?),
        durationMins: (data['durationMins'] as num?)?.toInt() ?? 0,
        description: data['description'] as String? ?? '',
        steps: List<String>.from(data['steps'] as List? ?? const []),
        tips: List<String>.from(data['tips'] as List? ?? const []),
        equipment: data['equipment'] as String? ?? '',
      );
}

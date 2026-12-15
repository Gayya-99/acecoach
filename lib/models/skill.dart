import 'package:flutter/material.dart';

/// The five tennis skills AceCoach teaches. Each skill has its own label,
/// icon and colour, used the same way on every screen.
enum Skill {
  serve('Serve', Icons.sports_tennis, Color(0xFF7C3AED)),
  forehand('Forehand', Icons.east, Color(0xFF2563EB)),
  backhand('Backhand', Icons.west, Color(0xFFDB2777)),
  volley('Volley', Icons.back_hand, Color(0xFFEA580C)),
  footwork('Footwork', Icons.directions_run, Color(0xFF0891B2));

  const Skill(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Reads a skill stored in Firestore as text, e.g. "serve".
  static Skill fromName(String? name) =>
      Skill.values.firstWhere((s) => s.name == name, orElse: () => Skill.serve);
}

/// Difficulty level of a drill or a player.
enum Level {
  beginner,
  intermediate,
  advanced;

  String get label => name[0].toUpperCase() + name.substring(1);

  static Level fromName(String? name) =>
      Level.values.firstWhere((l) => l.name == name, orElse: () => Level.beginner);
}

/// Quiz topics: the rules of tennis plus each skill.
enum QuizTopic {
  mixed('Mixed', Icons.shuffle_rounded, Color(0xFF0E9F6E)),
  rules('Rules', Icons.gavel, Color(0xFF475569)),
  serve('Serve', Icons.sports_tennis, Color(0xFF7C3AED)),
  forehand('Forehand', Icons.east, Color(0xFF2563EB)),
  backhand('Backhand', Icons.west, Color(0xFFDB2777)),
  volley('Volley', Icons.back_hand, Color(0xFFEA580C)),
  footwork('Footwork', Icons.directions_run, Color(0xFF0891B2));

  const QuizTopic(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static QuizTopic fromName(String? name) =>
      QuizTopic.values.firstWhere((t) => t.name == name, orElse: () => QuizTopic.rules);
}

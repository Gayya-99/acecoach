import 'package:flutter/material.dart';

/// The five tennis skills AceCoach teaches. Each skill has its own label,
/// icon and colour, used the same way on every screen.
enum Skill {
  serve('Serve', Icons.sports_tennis, Color(0xFF2E7D32)),
  forehand('Forehand', Icons.east, Color(0xFF1565C0)),
  backhand('Backhand', Icons.west, Color(0xFF6A1B9A)),
  volley('Volley', Icons.back_hand, Color(0xFFEF6C00)),
  footwork('Footwork', Icons.directions_run, Color(0xFFC62828));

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
  rules('Rules', Icons.gavel, Color(0xFF37474F)),
  serve('Serve', Icons.sports_tennis, Color(0xFF2E7D32)),
  forehand('Forehand', Icons.east, Color(0xFF1565C0)),
  backhand('Backhand', Icons.west, Color(0xFF6A1B9A)),
  volley('Volley', Icons.back_hand, Color(0xFFEF6C00)),
  footwork('Footwork', Icons.directions_run, Color(0xFFC62828));

  const QuizTopic(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static QuizTopic fromName(String? name) =>
      QuizTopic.values.firstWhere((t) => t.name == name, orElse: () => QuizTopic.rules);
}

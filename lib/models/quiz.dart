import 'package:cloud_firestore/cloud_firestore.dart';

import 'skill.dart';

/// A multiple-choice question from the quiz bank (read-only content).
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final QuizTopic topic;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory QuizQuestion.fromMap(String id, Map<String, dynamic> data) => QuizQuestion(
        id: id,
        topic: QuizTopic.fromName(data['topic'] as String?),
        question: data['question'] as String? ?? '',
        options: List<String>.from(data['options'] as List? ?? const []),
        correctIndex: (data['correctIndex'] as num?)?.toInt() ?? 0,
        explanation: data['explanation'] as String? ?? '',
      );
}

/// The player's score for one quiz attempt.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.topic,
    required this.score,
    required this.total,
    required this.takenAt,
  });

  final String id;
  final QuizTopic topic;
  final int score;
  final int total;
  final DateTime takenAt;

  int get percent => total == 0 ? 0 : (score * 100 / total).round();

  Map<String, dynamic> toMap() => {
        'topic': topic.name,
        'score': score,
        'total': total,
        'takenAt': Timestamp.fromDate(takenAt),
      };

  factory QuizResult.fromMap(String id, Map<String, dynamic> data) => QuizResult(
        id: id,
        topic: QuizTopic.fromName(data['topic'] as String?),
        score: (data['score'] as num).toInt(),
        total: (data['total'] as num).toInt(),
        takenAt: (data['takenAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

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

  /// From the decoded fields of a Firestore REST document.
  factory QuizQuestion.fromMap(String id, Map<String, dynamic> data) => QuizQuestion(
        id: id,
        topic: QuizTopic.fromName(data['topic'] as String?),
        question: data['question'] as String? ?? '',
        options: List<String>.from(data['options'] as List? ?? const []),
        correctIndex: (data['correctIndex'] as num?)?.toInt() ?? 0,
        explanation: data['explanation'] as String? ?? '',
      );

  /// A question is usable only if the correct answer is one of the options.
  bool get isValid => question.isNotEmpty && options.length >= 2 && correctIndex >= 0 && correctIndex < options.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic.name,
        'question': question,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> j) => QuizQuestion.fromMap(j['id'] as String, j);
}

/// The player's score for one quiz attempt.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.topic,
    required this.score,
    required this.total,
    required this.takenAt,
    this.note = '',
    this.updateTime,
    this.pending = false,
  });

  final String id;
  final QuizTopic topic;
  final int score;
  final int total;
  final DateTime takenAt;
  final String note; // the player's own reflection, can be edited (PATCH)
  final String? updateTime; // server version, used to detect conflicts
  final bool pending; // saved on the phone, not uploaded yet

  int get percent => total == 0 ? 0 : (score * 100 / total).round();

  /// Fields sent to the API.
  Map<String, dynamic> toFields() => {
        'topic': topic.name,
        'score': score,
        'total': total,
        'takenAt': takenAt.toUtc(),
        'note': note,
      };

  factory QuizResult.fromFields(String id, Map<String, dynamic> f, {String? updateTime}) => QuizResult(
        id: id,
        topic: QuizTopic.fromName(f['topic'] as String?),
        score: (f['score'] as num?)?.toInt() ?? 0,
        total: (f['total'] as num?)?.toInt() ?? 0,
        takenAt: (f['takenAt'] as DateTime?)?.toLocal() ?? DateTime.now(),
        note: f['note'] as String? ?? '',
        updateTime: updateTime,
      );

  QuizResult copyWith({String? note, String? updateTime, bool? pending}) => QuizResult(
        id: id,
        topic: topic,
        score: score,
        total: total,
        takenAt: takenAt,
        note: note ?? this.note,
        updateTime: updateTime ?? this.updateTime,
        pending: pending ?? this.pending,
      );

  /// For the cache on the phone (shared_preferences).
  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic.name,
        'score': score,
        'total': total,
        'takenAt': takenAt.toIso8601String(),
        'note': note,
        'updateTime': updateTime,
        'pending': pending,
      };

  factory QuizResult.fromJson(Map<String, dynamic> j) => QuizResult(
        id: j['id'] as String,
        topic: QuizTopic.fromName(j['topic'] as String?),
        score: (j['score'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        takenAt: DateTime.parse(j['takenAt'] as String),
        note: j['note'] as String? ?? '',
        updateTime: j['updateTime'] as String?,
        pending: j['pending'] as bool? ?? false,
      );
}

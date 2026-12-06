/// Every Firestore collection path in one place, so the paths are never
/// typed twice.
///
///   drills/{drillId}                 learning content (read-only)
///   quizQuestions/{questionId}       learning content (read-only)
///   users/{uid}                      player profile
///   users/{uid}/sessions/{id}        practice log
///   users/{uid}/plans/{id}           training plans
///   users/{uid}/quizResults/{id}     quiz scores
class FirestorePaths {
  FirestorePaths._();

  static const drills = 'drills';
  static const quizQuestions = 'quizQuestions';
  static String user(String uid) => 'users/$uid';
  static String sessions(String uid) => 'users/$uid/sessions';
  static String plans(String uid) => 'users/$uid/plans';
  static String quizResults(String uid) => 'users/$uid/quizResults';
}

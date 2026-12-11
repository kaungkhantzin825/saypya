class Exam {
  final int id;
  final String title;
  final String? description;
  final int durationMinutes;
  final double passingScore;
  final int? maxAttempts;
  final int questionsCount;
  final int totalPoints;
  final int attemptsUsed;
  final bool canAttempt;
  final bool isUnlocked;
  final double? bestScore;
  final bool passed;

  Exam({
    required this.id,
    required this.title,
    this.description,
    required this.durationMinutes,
    required this.passingScore,
    this.maxAttempts,
    required this.questionsCount,
    required this.totalPoints,
    required this.attemptsUsed,
    required this.canAttempt,
    required this.isUnlocked,
    this.bestScore,
    required this.passed,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    return Exam(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      durationMinutes: _toInt(json['duration_minutes']),
      passingScore: _toDouble(json['passing_score']),
      maxAttempts: json['max_attempts'] != null ? _toInt(json['max_attempts']) : null,
      questionsCount: _toInt(json['questions_count']),
      totalPoints: _toInt(json['total_points']),
      attemptsUsed: _toInt(json['attempts_used']),
      canAttempt: json['can_attempt'] as bool? ?? false,
      isUnlocked: json['is_unlocked'] as bool? ?? false,
      bestScore: _toNullableDouble(json['best_score']),
      passed: json['passed'] as bool? ?? false,
    );
  }
}

class ExamQuestion {
  final int id;
  final String question;
  final String type; // multiple_choice, true_false, etc.
  final int points;
  final int order;
  final List<dynamic> options;

  ExamQuestion({
    required this.id,
    required this.question,
    required this.type,
    required this.points,
    required this.order,
    required this.options,
  });

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    return ExamQuestion(
      id: json['id'] as int,
      question: json['question'] as String? ?? '',
      type: json['type'] as String? ?? 'multiple_choice',
      points: json['points'] as int? ?? 1,
      order: json['order'] as int? ?? 0,
      options: json['options'] is List ? (json['options'] as List) : [],
    );
  }
}

class ExamAttemptDetail {
  final int attemptId;
  final int examId;
  final String examTitle;
  final int durationMinutes;
  final double passingScore;
  final List<ExamQuestion> questions;

  ExamAttemptDetail({
    required this.attemptId,
    required this.examId,
    required this.examTitle,
    required this.durationMinutes,
    required this.passingScore,
    required this.questions,
  });

  factory ExamAttemptDetail.fromJson(Map<String, dynamic> json) {
    var qList = json['questions'];
    List<ExamQuestion> questions = [];
    if (qList is List) {
      questions = qList.map((e) => ExamQuestion.fromJson(e as Map<String, dynamic>)).toList();
    }
    
    var examObj = json['exam'] as Map<String, dynamic>? ?? {};

    return ExamAttemptDetail(
      attemptId: _toInt(json['attempt_id']),
      examId: _toInt(examObj['id']),
      examTitle: examObj['title'] as String? ?? '',
      durationMinutes: _toInt(examObj['duration_minutes']),
      passingScore: _toDouble(examObj['passing_score']),
      questions: questions,
    );
  }
}

class ExamResultDetail {
  final String examTitle;
  final int score;
  final int totalPoints;
  final double percentage;
  final bool passed;
  final double passingScore;
  final String status;
  final String? submittedAt;
  final List<ExamAnswerDetail> answers;

  ExamResultDetail({
    required this.examTitle,
    required this.score,
    required this.totalPoints,
    required this.percentage,
    required this.passed,
    required this.passingScore,
    required this.status,
    this.submittedAt,
    required this.answers,
  });

  factory ExamResultDetail.fromJson(Map<String, dynamic> json) {
    var ansList = json['answers'];
    List<ExamAnswerDetail> answers = [];
    if (ansList is List) {
      answers = ansList.map((e) => ExamAnswerDetail.fromJson(e as Map<String, dynamic>)).toList();
    }

    return ExamResultDetail(
      examTitle: json['exam_title'] as String? ?? '',
      score: _toInt(json['score']),
      totalPoints: _toInt(json['total_points']),
      percentage: _toDouble(json['percentage']),
      passed: json['passed'] as bool? ?? false,
      passingScore: _toDouble(json['passing_score']),
      status: json['status'] as String? ?? 'graded',
      submittedAt: json['submitted_at'] as String?,
      answers: answers,
    );
  }
}

class ExamAnswerDetail {
  final String question;
  final String type;
  final String yourAnswer;
  final String? correctAnswer;
  final bool isCorrect;
  final int pointsEarned;
  final int maxPoints;

  ExamAnswerDetail({
    required this.question,
    required this.type,
    required this.yourAnswer,
    this.correctAnswer,
    required this.isCorrect,
    required this.pointsEarned,
    required this.maxPoints,
  });

  factory ExamAnswerDetail.fromJson(Map<String, dynamic> json) {
    return ExamAnswerDetail(
      question: json['question'] as String? ?? '',
      type: json['type'] as String? ?? '',
      yourAnswer: json['your_answer']?.toString() ?? '',
      correctAnswer: json['correct_answer']?.toString(),
      isCorrect: json['is_correct'] as bool? ?? false,
      pointsEarned: _toInt(json['points_earned']),
      maxPoints: _toInt(json['max_points']),
    );
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

class Question {
  final String question;
  final List<String> choices;
  final String? correctAnswer; // Only available for teachers
  final int? index; // For student view
  final int timeLimit; // time limit in seconds for this question

  Question({
    required this.question,
    required this.choices,
    this.correctAnswer,
    this.index,
    this.timeLimit = 60, // default 60 seconds
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] ?? '',
      choices: List<String>.from(json['choices'] ?? []),
      correctAnswer: json['correct_answer'],
      index: json['index'],
      timeLimit: json['time_limit'] ?? 60,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'question': question,
      'choices': choices,
      'time_limit': timeLimit,
    };
    if (correctAnswer != null) {
      data['correct_answer'] = correctAnswer;
    }
    if (index != null) {
      data['index'] = index;
    }
    return data;
  }
}

class QuizResult {
  final String studentId;
  final List<String> answers;
  final int score;
  final DateTime submittedAt;
  final int timeTaken; // total time taken in seconds

  QuizResult({
    required this.studentId,
    required this.answers,
    required this.score,
    required this.submittedAt,
    this.timeTaken = 0,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      studentId: _extractObjectId(json['student_id']),
      answers: List<String>.from(json['answers'] ?? []),
      score: json['score'] ?? 0,
      submittedAt: DateTime.parse(
        json['submitted_at'] ?? DateTime.now().toIso8601String(),
      ),
      timeTaken: json['time_taken'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'answers': answers,
      'score': score,
      'submitted_at': submittedAt.toIso8601String(),
      'time_taken': timeTaken,
    };
  }

  static String _extractObjectId(dynamic objectId) {
    if (objectId is String) {
      return objectId;
    } else if (objectId is Map<String, dynamic> &&
        objectId.containsKey('\$oid')) {
      return objectId['\$oid'];
    }
    return objectId?.toString() ?? '';
  }
}

class Quiz {
  final String? id;
  final String title;
  final List<Question> questions;
  final String targetClassId;
  final String teacherId;
  final String courseId;
  final DateTime? dueDate;
  final int quizTimeLimit; // overall quiz time limit in seconds (0 = no limit)
  final bool autoSubmit; // auto-submit when time expires
  final List<QuizResult> results;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Quiz({
    this.id,
    required this.title,
    required this.questions,
    required this.targetClassId,
    required this.teacherId,
    required this.courseId,
    this.dueDate,
    this.quizTimeLimit = 0, // default 0 = no limit
    this.autoSubmit = true, // default true
    this.results = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: _extractObjectId(json['_id']),
      title: json['title'] ?? '',
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((q) => Question.fromJson(q))
          .toList(),
      targetClassId: _extractObjectId(json['target_class_id']),
      teacherId: _extractObjectId(json['teacher_id']),
      courseId: _extractObjectId(json['course_id']),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      quizTimeLimit: json['quiz_time_limit'] ?? 0,
      autoSubmit: json['auto_submit'] ?? true,
      results: (json['results'] as List<dynamic>? ?? [])
          .map((r) => QuizResult.fromJson(r))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'title': title,
      'questions': questions.map((q) => q.toJson()).toList(),
      'target_class_id': targetClassId,
      'teacher_id': teacherId,
      'course_id': courseId,
      'quiz_time_limit': quizTimeLimit,
      'auto_submit': autoSubmit,
      'results': results.map((r) => r.toJson()).toList(),
    };

    if (id != null) data['_id'] = id;
    if (dueDate != null) data['due_date'] = dueDate!.toIso8601String();
    if (createdAt != null) data['createdAt'] = createdAt!.toIso8601String();
    if (updatedAt != null) data['updatedAt'] = updatedAt!.toIso8601String();

    return data;
  }

  static String _extractObjectId(dynamic objectId) {
    if (objectId is String) {
      return objectId;
    } else if (objectId is Map<String, dynamic> &&
        objectId.containsKey('\$oid')) {
      return objectId['\$oid'];
    }
    return objectId?.toString() ?? '';
  }
}

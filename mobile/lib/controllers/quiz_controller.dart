import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz.dart';
import '../models/user.dart';
import '../utils/constants/api_constant.dart' as api_constant;
import '../services/api_service.dart';
import 'auth_controller.dart';

class QuizController {
  // Singleton pattern
  static final QuizController _instance = QuizController._internal();
  factory QuizController() => _instance;
  QuizController._internal();

  final AuthController _authController = AuthController();

  // Get authorization headers
  Map<String, String> get _headers {
    final token = _authController.token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Create a new quiz (Teacher only)
  Future<Map<String, dynamic>> createQuiz({
    required String title,
    required List<Question> questions,
    required String targetClassId,
    required String courseId,
    DateTime? dueDate,
  }) async {
    try {
      print('Creating quiz: $title');
      print('Create quiz URL: ${api_constant.quizzes}');

      final requestBody = {
        'title': title,
        'questions': questions.map((q) => q.toJson()).toList(),
        'target_class_id': targetClassId,
        'course_id': courseId,
        if (dueDate != null) 'due_date': dueDate.toIso8601String(),
      };

      print('Request body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(api_constant.quizzes),
        headers: _headers,
        body: jsonEncode(requestBody),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Quiz created successfully',
          'quiz': Quiz.fromJson(data),
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create quiz',
        };
      }
    } catch (e) {
      print('Create quiz error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Get list of quizzes (Teacher gets their own, Admin gets all)
  Future<Map<String, dynamic>> getMyQuizzes() async {
    try {
      print('Fetching my quizzes');
      print('Get quizzes URL: ${api_constant.quizzes}');

      final response = await http.get(
        Uri.parse(api_constant.quizzes),
        headers: _headers,
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final quizzes = data.map((quiz) => Quiz.fromJson(quiz)).toList();
        return {'success': true, 'quizzes': quizzes};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch quizzes',
        };
      }
    } catch (e) {
      print('Get quizzes error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Get quiz for student (without correct answers)
  Future<Map<String, dynamic>> getQuizForStudent(String quizId) async {
    try {
      print('Fetching quiz for student: $quizId');
      final url = '${api_constant.quizzes}/$quizId';
      print('Get quiz URL: $url');

      final response = await http.get(Uri.parse(url), headers: _headers);

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'quiz': Quiz.fromJson(data)};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch quiz',
        };
      }
    } catch (e) {
      print('Get quiz error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Submit quiz answers (Student only)
  Future<Map<String, dynamic>> submitQuiz({
    required String quizId,
    required String studentId,
    required List<String?> answers,
    required int score,
    required int timeTaken,
  }) async {
    try {
      print('Submitting quiz: $quizId');
      final url = '${api_constant.quizzes}/$quizId/submit';
      print('Submit quiz URL: $url');

      final requestBody = {
        'student_id': studentId,
        'answers': answers,
        'score': score,
        'submitted_at': DateTime.now().toIso8601String(),
        'time_taken': timeTaken,
      };

      print('Request body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(requestBody),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Quiz submitted successfully',
          'score': data['score'],
          'total': data['total'],
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit quiz',
        };
      }
    } catch (e) {
      print('Submit quiz error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Update quiz (Teacher only)
  Future<Map<String, dynamic>> updateQuiz(
    String quizId, {
    String? title,
    List<Question>? questions,
    String? targetClassId,
    String? courseId,
    DateTime? dueDate,
  }) async {
    try {
      print('Updating quiz: $quizId');
      final url = '${api_constant.quizzes}/$quizId';
      print('Update quiz URL: $url');

      final requestBody = <String, dynamic>{};
      if (title != null) requestBody['title'] = title;
      if (questions != null)
        requestBody['questions'] = questions.map((q) => q.toJson()).toList();
      if (targetClassId != null) requestBody['target_class_id'] = targetClassId;
      if (courseId != null) requestBody['course_id'] = courseId;
      if (dueDate != null) requestBody['due_date'] = dueDate.toIso8601String();

      print('Request body: ${jsonEncode(requestBody)}');

      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(requestBody),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Quiz updated successfully',
          'quiz': Quiz.fromJson(data),
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update quiz',
        };
      }
    } catch (e) {
      print('Update quiz error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Get quizzes for a specific class (Student view)
  // Update the getQuizzesByClassId method
  Future<Map<String, dynamic>> getQuizzesByClassId(String classId) async {
    try {
      print('Fetching quizzes for class ID: $classId');

      // Use the new student-specific endpoint
      final url = '${api_constant.url}quizzes/class/$classId';
      print('Get quizzes URL: $url');

      final response = await http.get(Uri.parse(url), headers: _headers);

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final quizzes = data.map((quiz) => Quiz.fromJson(quiz)).toList();

        return {'success': true, 'quizzes': quizzes};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch quizzes',
        };
      }
    } catch (e) {
      print('Get quizzes by class error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Alternative implementation using ApiService
  Future<Map<String, dynamic>> getQuizzesUsingApiService() async {
    try {
      final apiService = ApiService();
      final result = await apiService.get('quizzes');

      if (result['success'] == true) {
        final List<dynamic> data = result['data'];
        final quizzes = data.map((quiz) => Quiz.fromJson(quiz)).toList();
        return {'success': true, 'quizzes': quizzes};
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Failed to fetch quizzes',
        };
      }
    } catch (e) {
      print('Get quizzes using ApiService error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }
}

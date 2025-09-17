import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class CourseController extends ChangeNotifier {
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final ApiService _apiService = ApiService();
  final AuthController _authController = AuthController();

  /// Helper function to validate MongoDB ObjectId format
  bool isValidObjectId(String id) {
    final regex = RegExp(r'^[a-f\d]{24}$', caseSensitive: false);
    return regex.hasMatch(id);
  }

  Future<void> fetchCoursesByClass(String classId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate ObjectId format before making API call
      if (!isValidObjectId(classId)) {
        _errorMessage =
            'Invalid class ID format. Please check the class ID and try again.';
        print('Invalid class ID format: $classId');
        return;
      }

      print('Fetching courses for class ID: $classId');

      final result = await _apiService.get('courses/class/$classId');

      print('API result: $result');

      if (result['success'] == true) {
        final data = result['data'];
        if (data != null) {
          List<dynamic> coursesJson;

          if (data is List) {
            coursesJson = data;
          } else if (data is Map<String, dynamic> && data['courses'] != null) {
            coursesJson = data['courses'];
          } else {
            coursesJson = [];
          }

          _courses = coursesJson.map((json) {
            if (json is Map<String, dynamic>) {
              return Course.fromJson(json);
            } else {
              throw Exception('Invalid course data format');
            }
          }).toList();

          print('Loaded ${_courses.length} courses');
        } else {
          _courses = [];
          print('No courses data in response');
        }
      } else {
        _errorMessage = result['message'] ?? 'Failed to fetch courses';
        print('Failed to fetch courses: $_errorMessage');
      }
    } catch (e) {
      _errorMessage =
          'An error occurred while fetching courses. Please try again later.';
      print('Error fetching courses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCoursesBySubject(String subjectId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate ObjectId format before making API call
      if (!isValidObjectId(subjectId)) {
        _errorMessage =
            'Invalid subject ID format. Please check the subject ID and try again.';
        print('Invalid subject ID format: $subjectId');
        return;
      }

      print('Fetching courses for subject ID: $subjectId');

      final result = await _apiService.get('courses/subject/$subjectId');

      print('API result: $result');

      if (result['success'] == true) {
        final data = result['data'];
        if (data != null) {
          List<dynamic> coursesJson;

          if (data is List) {
            coursesJson = data;
          } else if (data is Map<String, dynamic> && data['courses'] != null) {
            coursesJson = data['courses'];
          } else {
            coursesJson = [];
          }

          _courses = coursesJson.map((json) {
            if (json is Map<String, dynamic>) {
              return Course.fromJson(json);
            } else {
              throw Exception('Invalid course data format');
            }
          }).toList();

          // Additional filtering to ensure subject ID matches
          _courses = _courses.where((course) {
            return course.subjectId == subjectId;
          }).toList();

          print('Loaded ${_courses.length} courses for subject ID: $subjectId');
        } else {
          _courses = [];
          print('No courses data in response');
        }
      } else {
        _errorMessage = result['message'] ?? 'Failed to fetch courses';
        print('Failed to fetch courses: $_errorMessage');
      }
    } catch (e) {
      _errorMessage =
          'An error occurred while fetching courses. Please try again later.';
      print('Error fetching courses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCoursesBySubjectAndClass(
    String subjectId,
    String classId,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate both ObjectId formats before making API call
      if (!isValidObjectId(subjectId)) {
        _errorMessage =
            'Invalid subject ID format. Please check the subject ID and try again.';
        print('Invalid subject ID format: $subjectId');
        return;
      }

      if (!isValidObjectId(classId)) {
        _errorMessage =
            'Invalid class ID format. Please check the class ID and try again.';
        print('Invalid class ID format: $classId');
        return;
      }

      print(
        'Fetching courses for subject ID: $subjectId and class ID: $classId',
      );

      // Fetch courses by subject first
      final subjectResult = await _apiService.get('courses/subject/$subjectId');

      if (subjectResult['success'] == true) {
        final subjectData = subjectResult['data'];
        List<Course> subjectCourses = [];

        if (subjectData != null) {
          List<dynamic> coursesJson;

          if (subjectData is List) {
            coursesJson = subjectData;
          } else if (subjectData is Map<String, dynamic> &&
              subjectData['courses'] != null) {
            coursesJson = subjectData['courses'];
          } else {
            coursesJson = [];
          }

          subjectCourses = coursesJson.map((json) {
            if (json is Map<String, dynamic>) {
              return Course.fromJson(json);
            } else {
              throw Exception('Invalid course data format');
            }
          }).toList();
        }

        // Filter courses by both subject ID and class ID
        _courses = subjectCourses.where((course) {
          final matchesSubject = course.subjectId == subjectId;
          final matchesClass = course.classInfo?.id == classId;
          print(
            'Course: ${course.title}, Subject Match: $matchesSubject, Class Match: $matchesClass',
          );
          return matchesSubject && matchesClass;
        }).toList();

        print(
          'Loaded ${_courses.length} courses for subject ID: $subjectId and class ID: $classId',
        );
      } else {
        _errorMessage = subjectResult['message'] ?? 'Failed to fetch courses';
        print('Failed to fetch courses: $_errorMessage');
      }
    } catch (e) {
      _errorMessage =
          'An error occurred while fetching courses. Please try again later.';
      print('Error fetching courses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearCourses() {
    _courses = [];
    notifyListeners();
  }
}

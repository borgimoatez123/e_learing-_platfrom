import 'package:flutter/foundation.dart';
import '../models/subject.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class SubjectController extends ChangeNotifier {
  List<Subject> _subjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Subject> get subjects => List.unmodifiable(_subjects);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final ApiService _apiService = ApiService();
  // Use the singleton instance instead of creating a new one
  final AuthController _authController = AuthController();

  Future<void> fetchSubjects() async {
    // Get current user's class ID
    final currentUser = _authController.currentUser;
    if (currentUser?.classId == null || currentUser!.classId!.isEmpty) {
      _errorMessage = 'No class ID found for current user';
      notifyListeners();
      return;
    }

    // Validate class ID format
    if (!Subject.isValidObjectId(currentUser.classId)) {
      _errorMessage = 'Invalid class ID format';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('Fetching subjects for class ID: ${currentUser.classId}');

      final result = await _apiService.get(
        'classes/${currentUser.classId}/subjects',
      );

      print('API result: $result');

      if (result['success'] == true) {
        final data = result['data'];
        if (data != null) {
          // Handle different possible response structures
          List<dynamic> subjectsJson;

          if (data is List) {
            // If data is directly a list of subjects
            subjectsJson = data;
          } else if (data is Map<String, dynamic> && data['subjects'] != null) {
            // If data is an object with a 'subjects' property
            subjectsJson = data['subjects'];
          } else {
            // If data is an object but doesn't have 'subjects' property
            // treat the entire data as a single subject or empty list
            subjectsJson = [];
          }

          _subjects = subjectsJson.map((json) {
            // Ensure json is a Map<String, dynamic>
            if (json is Map<String, dynamic>) {
              final subject = Subject.fromJson(json);

              // Validate subject ID
              if (!Subject.isValidObjectId(subject.id)) {
                print('Warning: Invalid subject ID format: ${subject.id}');
              }

              // Validate teacher ID if present
              if (subject.teacherId != null &&
                  !Subject.isValidObjectId(subject.teacherId)) {
                print(
                  'Warning: Invalid teacher ID format: ${subject.teacherId}',
                );
              }

              return subject;
            } else {
              throw Exception('Invalid subject data format');
            }
          }).toList();

          print('Loaded ${_subjects.length} subjects');

          // Log subject details for debugging
          for (var subject in _subjects) {
            print(
              'Subject: ${subject.name}, ID: ${subject.id}, Teacher ID: ${subject.teacherId}',
            );
          }
        } else {
          _subjects = [];
          print('No subjects data in response');
        }
      } else {
        _errorMessage = result['message'] ?? 'Failed to fetch subjects';
        print('Failed to fetch subjects: $_errorMessage');
      }
    } catch (e) {
      _errorMessage = 'An error occurred: ${e.toString()}';
      print('Error fetching subjects: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

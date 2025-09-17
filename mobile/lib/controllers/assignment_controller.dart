import '../models/assignment.dart';
import '../services/api_service.dart';
import '../services/upload_service.dart';
import 'auth_controller.dart';
import 'dart:io';

class AssignmentController {
  final ApiService _apiService = ApiService();
  final UploadService _uploadService = UploadService();
  final AuthController _authController = AuthController();

  Future<List<Assignment>> getAssignmentsForCurrentClass() async {
    try {
      final currentUser = _authController.currentUser;
      final classId = currentUser?.classId;

      if (classId == null || classId.isEmpty) {
        print('ERROR: No classId found for current user.');
        return [];
      }

      print('Fetching assignments for class ID: $classId');
      final result = await _apiService.get('assignments/class/$classId');
      print('Assignments API result: $result');

      if (result['success'] != true) {
        print('ERROR: ${result['message']}');
        return [];
      }

      final data = result['data'];
      // Handle either a direct list or a { assignments: [...] } shape
      final list = data is List
          ? data
          : (data is Map<String, dynamic> && data['assignments'] is List
                ? data['assignments']
                : <dynamic>[]);

      return list
          .map<Assignment>(
            (e) => Assignment.fromJson((e as Map).cast<String, dynamic>()),
          )
          .toList()
          // Redundant but safe to ensure classId matches
          .where((a) => a.classId == classId)
          .toList();
    } catch (e, st) {
      print('ERROR fetching assignments: $e\n$st');
      return [];
    }
  }

  Future<Map<String, dynamic>> submitAssignment({
    required String assignmentId,
    required File imageFile,
    Function(double)? onProgress,
  }) async {
    return await _uploadService.uploadImage(
      assignmentId: assignmentId,
      imageFile: imageFile,
      onProgress: onProgress,
    );
  }
}

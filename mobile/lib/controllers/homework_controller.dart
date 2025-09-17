import '../models/homework.dart';
import '../services/api_service.dart';

class HomeworkController {
  final ApiService _apiService = ApiService();

  // Get all homework assignments
  Future<List<Homework>> getAllHomework() async {
    try {
      final result = await _apiService.get('assignments');

      if (result['success']) {
        final List<dynamic> homeworkData = result['data']['assignments'];
        return homeworkData.map((hw) => _mapToHomework(hw)).toList();
      } else {
        // Return empty list if there's an error
        return [];
      }
    } catch (e) {
      print('Error fetching homework: ${e.toString()}');
      return [];
    }
  }

  // Get homework by subject
  Future<List<Homework>> getHomeworkBySubject(String subject) async {
    try {
      final result = await _apiService.get('assignments?subject=$subject');

      if (result['success']) {
        final List<dynamic> homeworkData = result['data']['assignments'];
        return homeworkData.map((hw) => _mapToHomework(hw)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching homework by subject: ${e.toString()}');
      return [];
    }
  }

  // Submit homework (mark as completed)
  Future<bool> markHomeworkAsCompleted(
    String homeworkId,
    bool isCompleted,
  ) async {
    try {
      final result = await _apiService.put('assignments/$homeworkId', {
        'isCompleted': isCompleted,
      });

      return result['success'];
    } catch (e) {
      print('Error updating homework status: ${e.toString()}');
      return false;
    }
  }

  // Helper method to map API response to Homework model
  Homework _mapToHomework(Map<String, dynamic> data) {
    return Homework(
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      dueDate: data['dueDate'] != null
          ? DateTime.parse(data['dueDate'])
          : DateTime.now().add(const Duration(days: 7)),
      isChecked: data['isCompleted'] ?? false,
    );
  }
}

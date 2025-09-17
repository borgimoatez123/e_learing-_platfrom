import 'package:flutter/foundation.dart';
import '../models/timetable.dart';
import '../services/api_service.dart';
import '../controllers/auth_controller.dart';

class TimetableController extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthController _authController = AuthController();

  List<Timetable> _timetables = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Timetable> get timetables => _timetables;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get timetable for a specific day
  Timetable? getTimetableForDay(String day) {
    try {
      return _timetables.firstWhere(
        (timetable) => timetable.day.toLowerCase() == day.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // Fetch timetables for the logged-in user's class
  Future<void> fetchTimetables() async {
    if (_authController.currentUser?.classId == null) {
      _errorMessage = 'No class ID found for current user';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        'timetables?class_id=${_authController.currentUser!.classId}',
      );

      if (response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        _timetables = data.map((json) => Timetable.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = response['message'] ?? 'Failed to fetch timetables';
        _timetables = [];
      }
    } catch (e) {
      _errorMessage = 'Error fetching timetables: ${e.toString()}';
      _timetables = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get all days that have timetables
  List<String> getAvailableDays() {
    return _timetables.map((t) => t.day).toList();
  }

  // Clear data
  void clearData() {
    _timetables = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}

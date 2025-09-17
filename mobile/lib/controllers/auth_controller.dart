import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/class.dart';
import '../utils/constants/api_constant.dart' as api_constant;
import '../services/api_service.dart';

class AuthController {
  // Singleton pattern

  static final AuthController _instance = AuthController._internal();
  factory AuthController() => _instance;

  AuthController._internal();

  // Current user
  User? _currentUser;
  User? get currentUser => _currentUser;

  // Token
  String? _token;
  String? get token => _token;

  // Login method
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('Attempting login with email: $email');
      print('Login URL: ${api_constant.login}');

      final response = await http.post(
        Uri.parse(api_constant.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      final data = jsonDecode(response.body);

      // Inside login method, after decoding response data
      if (response.statusCode == 200) {
        _token = data['token'];
        final userData = data['user'];
        if (userData != null) {
          _currentUser = User.fromJson(userData);
        }
        // Save user data to shared preferences (this already saves the token)
        await _saveUserData(_token!, userData);
        // Remove this duplicate line:
        // final prefs = await SharedPreferences.getInstance();
        // await prefs.setString('token', _token!);

        print('Login successful. Token saved: ${_token?.substring(0, 10)}...');
        return {
          'success': true,
          'message': 'Login successful',
          'token': _token,
        };
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      print('Login error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Method to check if token exists and load it
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString('token');
    final userData = prefs.getString('user');
    if (storedToken != null && userData != null) {
      _token = storedToken;
      _currentUser = User.fromJson(jsonDecode(userData));
      return true;
    }
    return false;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    if (_token != null && _currentUser != null) {
      return true;
    }

    // Try to load from shared preferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userData = prefs.getString('user');

    if (token != null && userData != null) {
      _token = token;
      _currentUser = User.fromJson(jsonDecode(userData));
      return true;
    }

    return false;
  }

  // Logout method
  Future<void> logout() async {
    _token = null;
    _currentUser = null;

    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  // Save user data to shared preferences
  Future<void> _saveUserData(
    String token,
    Map<String, dynamic> userData,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('user', jsonEncode(userData));
  }

  // Register method
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String role,
    String educationCode,
    String phone,
  ) async {
    try {
      print('Attempting registration with email: $email');
      print('Register URL: ${api_constant.register}');

      final requestBody = {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'education_code': educationCode,
        'profile': {
          'phone': phone,
          'photo_url': '', // Use empty string instead of null
        },
      };

      print('Request body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(api_constant.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Check if response is HTML (error page) instead of JSON
      if (response.body.trim().startsWith('<')) {
        print('Server returned HTML instead of JSON - likely a server error');
        return {
          'success': false,
          'message':
              'Server error: Invalid response format. Check server logs.',
        };
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message':
              data['message'] ??
              'Registration successful. Waiting for admin approval.',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      print('Registration error: ${e.toString()}');
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  // Add this method to fetch class data by ID
  // Add this import at the top

  Future<ClassModel?> getClassById(String classId) async {
    try {
      print('Fetching class data for ID: $classId');

      final apiService = ApiService();
      final result = await apiService.get('classes/$classId');

      print('API Service result: $result');

      if (result['success'] == true) {
        final classData = result['data'];
        print('Class data received: $classData');
        return ClassModel.fromJson(classData);
      } else {
        print('Failed to fetch class: ${result['message']}');
        return null;
      }
    } catch (e) {
      print('Error fetching class data: ${e.toString()}');
      return null;
    }
  }

  // Add this new method after the existing getClassById method
  Future<String?> getClassNameById(String classId) async {
    try {
      print('Fetching class name for ID: $classId');

      final apiService = ApiService();
      final result = await apiService.get('classes/$classId/name');

      print('API Service result for class name: $result');

      if (result['success'] == true) {
        final classNameData = result['data'];
        print('Class name data received: $classNameData');
        return classNameData['name'] as String?;
      } else {
        print('Failed to fetch class name: ${result['message']}');
        return null;
      }
    } catch (e) {
      print('Error fetching class name: ${e.toString()}');
      return null;
    }
  }

  // Add this method to verify token validity
  Future<bool> verifyToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        print('No token found in SharedPreferences');
        return false;
      }

      print(
        'Token found: ${token.substring(0, 10)}... (length: ${token.length})',
      );

      // Test the token with a simple API call
      final apiService = ApiService();
      final result = await apiService.get(
        'auth/verify',
      ); // Adjust endpoint as needed

      if (result['success'] == true) {
        print('Token is valid');
        return true;
      } else {
        print('Token validation failed: ${result['message']}');
        return false;
      }
    } catch (e) {
      print('Token verification error: \$e');
      return false;
    }
  }
}

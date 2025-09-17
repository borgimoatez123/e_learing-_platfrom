import 'dart:io';
import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants/api_constant.dart' as api_constant;
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import '../controllers/auth_controller.dart'; // Add this import

class UploadService {
  static final UploadService _instance = UploadService._internal();
  factory UploadService() => _instance;
  UploadService._internal();

  Dio? _dio;
  final AuthController _authController = AuthController(); // Add this

  Dio get dio {
    _dio ??= Dio()
      ..options.connectTimeout = const Duration(seconds: 30)
      ..options.receiveTimeout = const Duration(seconds: 30);
    return _dio!;
  }

  // Update this method to use AuthController
  Future<String?> _getToken() async {
    // First try to get from AuthController
    String? token = _authController.token;

    if (token == null) {
      // Fallback to SharedPreferences and sync with AuthController
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('token');
      if (token != null) {
        // Try to auto-login to sync the AuthController
        await _authController.tryAutoLogin();
        token = _authController.token;
      }
    }

    print(
      'Retrieved token: ${token != null ? "[TOKEN EXISTS - Length: ${token.length}]" : "[NULL]"}',
    );
    if (token != null) {
      print(
        'Token preview: ${token.length > 20 ? token.substring(0, 20) + "..." : token}',
      );
    }
    return token;
  }

  String _getEmulatorUrl(String url) {
    return url.replaceAll('localhost', '10.0.2.2');
  }

  Future<Map<String, dynamic>> uploadImage({
    required String assignmentId,
    required File imageFile,
    Function(double)? onProgress,
  }) async {
    try {
      print('=== UPLOAD DEBUG START ===');

      // Ensure user is logged in
      final isLoggedIn = await _authController.isLoggedIn();
      if (!isLoggedIn) {
        print('ERROR: User not logged in');
        return {
          'success': false,
          'message': 'Please login again to upload files.',
        };
      }

      final token = await _getToken();

      if (token == null || token.isEmpty) {
        print('ERROR: Token is null or empty');
        return {
          'success': false,
          'message': 'Authentication token not found. Please login again.',
        };
      }

      // Enhanced token format validation
      if (token.length < 20) {
        print('ERROR: Token appears to be too short: $token');
        return {
          'success': false,
          'message': 'Invalid authentication token format. Please login again.',
        };
      }

      // Fix: Remove /api from base URL properly and avoid double /api/
      final baseUrl = _getEmulatorUrl(
        api_constant.url.replaceAll(RegExp(r'/api/?$'), ''),
      );
      final uploadUrl = "$baseUrl/api/assignments/$assignmentId/submit";

      print("Upload URL: $uploadUrl");
      print("Assignment ID: $assignmentId");
      print("Image file path: ${imageFile.path}");
      print("Authorization header: Bearer ${token.substring(0, 10)}...");
      print("Current user: ${_authController.currentUser?.name ?? 'Unknown'}");

      // Alternative filename extraction without path package
      final filename = imageFile.path.split(Platform.pathSeparator).last;
      print("Filename: $filename");

      // Get MIME type based on file extension
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      print("MIME type: $mimeType");

      // Create form data with explicit content type
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: filename,
          contentType: MediaType.parse(mimeType),
        ),
      });

      print('=== SENDING REQUEST ===');
      // Upload with progress tracking
      final response = await dio.post(
        uploadUrl,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
        ),
        onSendProgress: (sent, total) {
          if (onProgress != null && total > 0) {
            final progress = sent / total;
            onProgress(progress);
          }
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('=== UPLOAD SUCCESS ===');
        return {
          'success': true,
          'data': response.data,
          'message': 'Image uploaded successfully!',
        };
      } else {
        print('=== UPLOAD FAILED - Status: ${response.statusCode} ===');
        return {
          'success': false,
          'message': response.data['message'] ?? 'Upload failed',
          'statusCode': response.statusCode,
        };
      }
    } on DioException catch (e) {
      print('=== DIO EXCEPTION ===');
      print('Exception type: ${e.type}');
      print('Exception message: ${e.message}');
      if (e.response != null) {
        print('Response status: ${e.response?.statusCode}');
        print('Response data: ${e.response?.data}');

        // Handle specific authentication errors
        if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
          // Token might be expired, try to logout and ask user to login again
          await _authController.logout();
          return {
            'success': false,
            'message': 'Your session has expired. Please login again.',
          };
        }
      }

      String errorMessage = 'Upload failed';

      if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage =
            'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Upload timeout. Please try again.';
      } else if (e.response != null) {
        // Extract the actual error message from server response
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? 'Server error occurred';
        } else if (responseData is String) {
          errorMessage = responseData;
        } else {
          errorMessage = 'Server error occurred';
        }
      } else {
        errorMessage = 'Network error: ${e.message}';
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      print('=== GENERAL EXCEPTION ===');
      print('Exception: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }
}

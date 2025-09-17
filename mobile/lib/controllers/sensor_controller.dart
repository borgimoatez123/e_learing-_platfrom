import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sensor.dart';
import '../utils/constants/api_constant.dart';

class SensorController {
  static const String _baseUrl = sensorsRecent;

  Future<SensorData?> getRecentSensorData() async {
    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final dynamic jsonResponse = json.decode(response.body);

        // Handle array response format
        if (jsonResponse is List && jsonResponse.isNotEmpty) {
          // Take the first (most recent) sensor data from the array
          return SensorData.fromJson(jsonResponse[0] as Map<String, dynamic>);
        } else if (jsonResponse is Map<String, dynamic>) {
          // Handle single object response (fallback)
          if (jsonResponse.containsKey('data')) {
            return SensorData.fromJson(jsonResponse['data']);
          } else {
            return SensorData.fromJson(jsonResponse);
          }
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('Failed to load sensor data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sensor data: $e');
    }
  }
}

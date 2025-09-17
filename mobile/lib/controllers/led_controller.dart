import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants/api_constant.dart';

class LedController {
  static const String _baseUrl = ledControl;

  Future<bool> toggleLed(bool isOn) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'led': isOn ? 'on' : 'off',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Failed to control LED: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error controlling LED: $e');
    }
  }

  Future<bool> turnOnLed() async {
    return await toggleLed(true);
  }

  Future<bool> turnOffLed() async {
    return await toggleLed(false);
  }
}
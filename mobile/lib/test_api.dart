import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'utils/constants/api_constant.dart' as api_constant;

class TestApiScreen extends StatefulWidget {
  const TestApiScreen({super.key});

  @override
  State<TestApiScreen> createState() => _TestApiScreenState();
}

class _TestApiScreenState extends State<TestApiScreen> {
  String _result = 'Press the button to test API connection';
  bool _isLoading = false;

  Future<void> _testApiConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing connection...';
    });

    try {
      // For Android emulator, we need to use 10.0.2.2 instead of localhost
      final loginUrl = api_constant.login.replaceAll('localhost', '10.0.2.2');
      print('Testing connection to: $loginUrl');

      // First, try a simple GET request to check if the server is reachable
      final baseUrl = api_constant.url.replaceAll('localhost', '10.0.2.2');
      print('Base URL: $baseUrl');
      final pingResponse = await http.get(Uri.parse(baseUrl));
      print('Base URL ping response: ${pingResponse.statusCode}');

      // Then try the actual login endpoint with a POST request
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': 'test@example.com',
          'password': 'password123',
        }),
      );

      setState(() {
        _result =
            'Status Code: ${response.statusCode}\n\nResponse Body: ${response.body}';
      });
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Connection Test')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _testApiConnection,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Test API Connection'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Result:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(child: Text(_result)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

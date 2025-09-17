import 'package:flutter/material.dart';
import '../utils/constants/colors.dart';

class NextScreen extends StatelessWidget {
  const NextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Theme Colors Demo',
          style: TextStyle(color: TColors.textPrimary),
        ),
        backgroundColor: TColors.primary,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Primary Color Text
              Text(
                'Hello Primary!',
                style: TextStyle(
                  color: TColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Secondary Color Text
              Text(
                'Hello Secondary!',
                style: TextStyle(
                  color: TColors.secondary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Error Color Text
              Text(
                'Hello Error!',
                style: TextStyle(
                  color: TColors.error,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Success Color Text
              Text(
                'Hello Success!',
                style: TextStyle(
                  color: TColors.success,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Container with background color
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: TColors.lightContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Hello in Container!',
                  style: TextStyle(
                    color: TColors.textSecondary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
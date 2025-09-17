import 'package:flutter/material.dart';
import '../utils/constants/colors.dart';
import 'markhomescreenok.dart';

class MarkHomeworkScreenTwo extends StatelessWidget {
  const MarkHomeworkScreenTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 242, 255, 201),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch, // This helps center the text
            children: [
              // Heading
              const Text(
                'Student Exam',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4B5563),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Illustration
              Center(
                child: SizedBox(
                  height: 300,
                  child: Image.asset(
                    'assets/images/iccons2.webp',
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Floating Action Button
 floatingActionButton: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: TColors.primary,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
           onTap: () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MarkHomeworkScreenok()),
      );
    },
            child: const Center(
              child: Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
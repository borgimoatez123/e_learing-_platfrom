import 'package:flutter/material.dart';
import '../utils/constants/colors.dart';
import 'markhomescreenTwo.dart';  

class MarkHomeworkScreen extends StatelessWidget {
  const MarkHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5E8C7), // Light beige background
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Heading
            Text(
              'Mark Homework as completed',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: TColors.textDarkGrey,
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Illustration
            SizedBox(
              height: 300,
              child: Image.asset(
                'assets/images/icons1.webp',
                fit: BoxFit.contain,
              ),
            ),
          ],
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
                MaterialPageRoute(builder: (context) => const MarkHomeworkScreenTwo()), // Fix navigation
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
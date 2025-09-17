import 'package:flutter/material.dart';
import '../utils/constants/colors.dart';
import 'login/login_screen.dart';

class MarkHomeworkScreenok extends StatelessWidget {
  const MarkHomeworkScreenok({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 198, 234), // Light beige background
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
                'assets/images/okicons.webp',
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
        MaterialPageRoute(builder: (context) =>  LoginScreen()),
      );
    },
            child: const Center(
              child: Icon(
                  Icons.check,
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
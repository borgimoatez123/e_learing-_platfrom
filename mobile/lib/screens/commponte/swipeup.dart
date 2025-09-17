import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../login/login_screen.dart';
import '../home/homescrren.dart';
import '../assignments/assignments_list_screen.dart';
import '../calinder/calendarScreen.dart';
import '../quizes/quiz_board_screen.dart';
import '../../screens/tasketodo/task_screen.dart';
import '../../controllers/task_controller.dart';
import '../subject/subject_screen.dart';
import '../controlle/controlle_screen.dart';

class SwipeUpMenu extends StatelessWidget {
  const SwipeUpMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (BuildContext context, ScrollController controller) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF6A4C93), Color(0xFF5A2BA9), Color(0xFF4A1A7F)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 15,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ListView(
              controller: controller,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Profile Section
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF5A2BA9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Smart School',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '2025-2026',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                // 3x3 Grid Layout
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 25,
                    childAspectRatio: 0.85,
                    children: [
                      _buildMenuItem(
                        context,
                        Icons.dashboard_rounded,
                        'Dashboard',
                        const Color(0xFF4CAF50),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.assignment_rounded,
                        'Homework',
                        const Color(0xFF2196F3),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.quiz_rounded,
                        'Quiz',
                        const Color(0xFFFF9800),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.library_books_rounded,
                        'Subjects',
                        const Color(0xFF9C27B0),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.task_alt_rounded,
                        'My Tasks',
                        const Color(0xFFE91E63),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.calendar_today_rounded,
                        'Calendar',
                        const Color(0xFF00BCD4),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.settings_applications_rounded,
                        'IT Control',
                        const Color(0xFFFF5722),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.person_rounded,
                        'Profile',
                        const Color(0xFF607D8B),
                      ),
                      _buildMenuItem(
                        context,
                        Icons.settings_rounded,
                        'Settings',
                        const Color(0xFF795548),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Logout Button
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: TextButton.icon(
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove('token');
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      label: const Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Enhanced _buildMenuItem function with modern design
Widget _buildMenuItem(
  BuildContext context,
  IconData icon,
  String label,
  Color accentColor,
) {
  return GestureDetector(
    onTap: () {
      final lowerLabel = label.toLowerCase();
      if (lowerLabel == 'dashboard') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else if (lowerLabel == 'homework') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AssignmentsListScreen(),
          ),
        );
      } else if (lowerLabel == 'calendar') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CalendarScreen()),
        );
      } else if (lowerLabel == 'quiz') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const QuizBoardScreen()),
        );
      } else if (lowerLabel == 'my tasks') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider(
              create: (_) => TaskController(),
              child: const TaskScreen(),
            ),
          ),
        );
      } else if (lowerLabel == 'subjects') {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SubjectScreen()),
        );
      } else if (lowerLabel == 'it control') {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const ControlleScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.easeInOutCubic;

                  var tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: curve));

                  return SlideTransition(
                    position: animation.drive(tween),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
                const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
              border: Border.all(color: accentColor.withOpacity(0.2), width: 1),
            ),
            child: Icon(icon, color: accentColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    ),
  );
}

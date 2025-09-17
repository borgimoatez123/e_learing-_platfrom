import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/constants/colors.dart';

class TeacherQuickActionsWidget extends StatelessWidget {
  const TeacherQuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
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

                // Teacher Profile Section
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
                        Icons.school_rounded,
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
                        'Teacher Dashboard',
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
                          'Quick Actions',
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

                // Teacher-specific 3x3 Grid Layout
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
                      _buildTeacherMenuItem(
                        context,
                        Icons.add_circle_outline_rounded,
                        'Create Course',
                        const Color(0xFF4CAF50),
                        'create_course',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.assignment_outlined,
                        'New Assignment',
                        const Color(0xFF2196F3),
                        'create_assignment',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.quiz_rounded,
                        'Create Quiz',
                        const Color(0xFFFF9800),
                        'create_quiz',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.campaign_rounded,
                        'Add Notice',
                        const Color(0xFF9C27B0),
                        'add_notice',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.schedule_rounded,
                        'Schedule Class',
                        const Color(0xFFE91E63),
                        'schedule_class',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.analytics_rounded,
                        'View Reports',
                        const Color(0xFF00BCD4),
                        'view_reports',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.people_rounded,
                        'Manage Students',
                        const Color(0xFFFF5722),
                        'manage_students',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.grade_rounded,
                        'Grade Book',
                        const Color(0xFF607D8B),
                        'grade_book',
                      ),
                      _buildTeacherMenuItem(
                        context,
                        Icons.settings_rounded,
                        'Settings',
                        const Color(0xFF795548),
                        'settings',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Quick Stats Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Active Courses', '5', Icons.book_rounded),
                      _buildStatItem('Students', '120', Icons.people_rounded),
                      _buildStatItem(
                        'Assignments',
                        '8',
                        Icons.assignment_rounded,
                      ),
                    ],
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

  Widget _buildTeacherMenuItem(
    BuildContext context,
    IconData icon,
    String label,
    Color accentColor,
    String action,
  ) {
    return GestureDetector(
      onTap: () => _handleTeacherAction(context, action),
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
                border: Border.all(
                  color: accentColor.withOpacity(0.2),
                  width: 1,
                ),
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

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  void _handleTeacherAction(BuildContext context, String action) {
    HapticFeedback.selectionClick();
    Navigator.pop(context);

    String message = '';
    switch (action) {
      case 'create_course':
        message = 'Opening Course Creation screen...';
        // TODO: Navigate to course creation screen
        break;
      case 'create_assignment':
        message = 'Opening Assignment Creation screen...';
        // TODO: Navigate to assignment creation screen
        break;
      case 'create_quiz':
        message = 'Opening Quiz Creation screen...';
        // TODO: Navigate to quiz creation screen
        break;
      case 'add_notice':
        message = 'Opening Notice Creation screen...';
        // TODO: Navigate to notice creation screen
        break;
      case 'schedule_class':
        message = 'Opening Class Scheduling screen...';
        // TODO: Navigate to class scheduling screen
        break;
      case 'view_reports':
        message = 'Opening Reports Dashboard...';
        // TODO: Navigate to reports screen
        break;
      case 'manage_students':
        message = 'Opening Student Management screen...';
        // TODO: Navigate to student management screen
        break;
      case 'grade_book':
        message = 'Opening Grade Book...';
        // TODO: Navigate to grade book screen
        break;
      case 'settings':
        message = 'Opening Settings...';
        // TODO: Navigate to settings screen
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF5A2BA9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../utils/constants/colors.dart';
import '../../models/quiz.dart';
import '../../controllers/auth_controller.dart';
import 'package:intl/intl.dart';

class QuizCard extends StatelessWidget {
  final Quiz quiz;
  final Color backgroundColor;
  final String courseName;
  final String teacherName;
  final bool isCompleted;
  final int? userScore;
  final int? totalQuestions;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.backgroundColor,
    required this.courseName,
    required this.teacherName,
    this.isCompleted = false,
    this.userScore,
    this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(isDark ? 0.05 : 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Completion overlay for completed quizzes
            if (isCompleted)
              Container(
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                ),
              ),

            // Main content - Made scrollable to prevent overflow
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16), // Reduced padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize:
                      MainAxisSize.min, // Important: Use minimum space
                  children: [
                    // Header with icon and questions count/score
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Quiz icon with background
                        Container(
                          padding: const EdgeInsets.all(8), // Reduced padding
                          decoration: BoxDecoration(
                            color: isCompleted 
                                ? Colors.green.withOpacity(0.15)
                                : TColors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isCompleted ? Icons.check_circle : Icons.quiz_rounded,
                            color: isCompleted ? Colors.green : TColors.primary,
                            size: 24, // Reduced size
                          ),
                        ),

                        // Score display or questions count badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ), // Reduced padding
                          decoration: BoxDecoration(
                            color: isCompleted ? Colors.green : TColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            isCompleted && userScore != null && totalQuestions != null
                                ? '$userScore/$totalQuestions'
                                : '${quiz.questions.length} Q',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 9, // Reduced font size
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12), // Reduced spacing
                    
                    // Completion status badge
                    if (isCompleted) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 12,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Completed',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    
                    // Quiz Title - Main focus
                    Text(
                      quiz.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        // Changed from titleLarge
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : TColors.textSecondary,
                        fontSize:
                            11, // Fixed font size (was 9, now proper size)
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 12), // Reduced spacing
                    // Course and Teacher info - Simplified layout
                    Column(
                      children: [
                        // Course Name
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(
                                4,
                              ), // Reduced padding
                              decoration: BoxDecoration(
                                color: TColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.book_rounded,
                                size: 14,
                                color: TColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Course',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.6)
                                          : TColors.textgrey,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    courseName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.9)
                                          : TColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12, // Reduced font size
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5), // Reduced spacing
                        // Teacher Name
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(
                                4,
                              ), // Reduced padding
                              decoration: BoxDecoration(
                                color: TColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                size: 14,
                                color: TColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Teacher',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.6)
                                          : TColors.textgrey,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    teacherName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.9)
                                          : TColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12, // Reduced font size
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Due Date (if available) - Simplified
                    if (quiz.dueDate != null) ...[
                      const SizedBox(height: 10), // Reduced spacing
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ), // Reduced padding
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 12,
                              color: isDark
                                  ? Colors.white.withOpacity(0.7)
                                  : TColors.textgrey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat(
                                'MMM dd',
                              ).format(quiz.dueDate!), // Shortened date format
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? Colors.white.withOpacity(0.8)
                                    : TColors.textgrey,
                                fontWeight: FontWeight.w500,
                                fontSize: 10, // Reduced font size
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

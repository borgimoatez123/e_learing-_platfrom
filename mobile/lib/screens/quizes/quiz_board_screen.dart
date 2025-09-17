import 'package:flutter/material.dart';
import '../../controllers/quiz_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/quiz.dart';
import '../../models/user.dart';
import '../../utils/constants/colors.dart';
import 'quiz_card.dart';
import '../commponte/swipeup.dart';
import 'quiz_screen.dart';

class QuizBoardScreen extends StatefulWidget {
  const QuizBoardScreen({super.key});

  @override
  State<QuizBoardScreen> createState() => _QuizBoardScreenState();
}

class _QuizBoardScreenState extends State<QuizBoardScreen> {
  final QuizController _quizController = QuizController();
  final AuthController _authController = AuthController();

  List<Quiz> _quizzes = [];
  bool _isLoading = true;
  String? _errorMessage;
  User? _currentUser;

  // Card background colors - now theme-aware
  List<Color> get _cardColors {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? [
            TColors.darkContainer,
            const Color(0xFF2D3748), // Dark Blue
            const Color(0xFF2F855A), // Dark Green
            const Color(0xFF744210), // Dark Orange
            const Color(0xFF553C9A), // Dark Purple
            const Color(0xFF2C5282), // Dark Blue variant
          ]
        : [
            TColors.cardPurple,
            TColors.cardBlue,
            TColors.cardGreen,
            const Color(0xFFFFE3E3), // Light Pink
            const Color(0xFFFFF3E0), // Light Orange
            const Color(0xFFE8F5E9), // Light Green
          ];
  }

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  // Helper method to check if current user has completed a quiz
  bool _isQuizCompleted(Quiz quiz) {
    if (_currentUser?.id == null) return false;
    
    return quiz.results.any((result) => result.studentId == _currentUser!.id);
  }

  // Helper method to get user's score for a completed quiz
  int? _getUserScore(Quiz quiz) {
    if (_currentUser?.id == null) return null;
    
    final userResult = quiz.results.firstWhere(
      (result) => result.studentId == _currentUser!.id,
      orElse: () => throw StateError('No result found'),
    );
    
    try {
      return userResult.score;
    } catch (e) {
      return null;
    }
  }

  Future<void> _loadQuizzes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get current user
      if (_authController.currentUser == null) {
        await _authController.tryAutoLogin();
      }

      _currentUser = _authController.currentUser;

      if (_currentUser == null) {
        setState(() {
          _errorMessage = 'Please log in to view quizzes';
          _isLoading = false;
        });
        return;
      }

      // Check if user has a class assigned
      if (_currentUser?.classId == null || _currentUser!.classId!.isEmpty) {
        setState(() {
          _errorMessage =
              'No class assigned to your account. Please contact your administrator.';
          _isLoading = false;
        });
        return;
      }

      // Fetch quizzes for the student's class using the new endpoint
      final result = await _quizController.getQuizzesByClassId(
        _currentUser!.classId!,
      );

      if (result['success'] == true) {
        setState(() {
          _quizzes = result['quizzes'] as List<Quiz>;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Failed to load quizzes';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshQuizzes() async {
    await _loadQuizzes();
  }

  void _showSwipeUpMenu() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const SwipeUpMenu(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: _showSwipeUpMenu,
        backgroundColor: TColors.primary,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.keyboard_arrow_up,
          color: Colors.white,
          size: 30,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
        backgroundColor: TColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: theme.appBarTheme.iconTheme?.color ?? TColors.textwhite,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
            Text(
              'Quiz Board',
              style: theme.textTheme.titleLarge?.copyWith(
                color: TColors.textwhite,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_currentUser != null)
              Text(
                '${_currentUser!.role.toUpperCase()} - Class: ${_currentUser!.classId ?? "N/A"}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: TColors.textwhite.withOpacity(0.8),
                  fontSize: 10,
                ),
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: theme.appBarTheme.iconTheme?.color ?? TColors.textwhite,
            ),
            onPressed: _refreshQuizzes,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(TColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: TColors.error),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(color: TColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshQuizzes,
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                foregroundColor: TColors.textwhite,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_quizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 64,
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text('No quizzes available', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Check back later for new quizzes',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshQuizzes,
      color: TColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with quiz count
            Row(
              children: [
                Icon(Icons.quiz_outlined, color: TColors.primary, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Available Quizzes (${_quizzes.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2-column grid of quiz cards
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _quizzes.length,
                itemBuilder: (context, index) {
                  final quiz = _quizzes[index];
                  final backgroundColor =
                      _cardColors[index % _cardColors.length];
                  final isCompleted = _isQuizCompleted(quiz);
                  final userScore = isCompleted ? _getUserScore(quiz) : null;

                  return GestureDetector(
                    onTap: () {
                      _showQuizDetails(quiz, isCompleted);
                    },
                    child: QuizCard(
                      quiz: quiz,
                      backgroundColor: backgroundColor,
                      courseName: 'Course',
                      teacherName: 'Teacher',
                      isCompleted: isCompleted,
                      userScore: userScore,
                      totalQuestions: quiz.questions.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuizDetails(Quiz quiz, bool isCompleted) {
    final theme = Theme.of(context);
    final userScore = isCompleted ? _getUserScore(quiz) : null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.dialogBackgroundColor,
        title: Text(
          quiz.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Questions: ${quiz.questions.length}',
              style: theme.textTheme.bodyMedium,
            ),
            if (quiz.dueDate != null) ...[
              const SizedBox(height: 8),
              Text(
                'Due Date: ${quiz.dueDate!.day}/${quiz.dueDate!.month}/${quiz.dueDate!.year}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
            
            // Show completion status and score
            if (isCompleted) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Quiz Completed',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (userScore != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Your Score: $userScore/${quiz.questions.length}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have already completed this quiz and cannot retake it.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              Text(
                'Ready to start this quiz?',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
            ),
          ),

          // Conditional button based on completion status
          ElevatedButton(
            onPressed: isCompleted ? null : () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => QuizScreen(quiz: quiz)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted ? Colors.grey : TColors.primary,
              foregroundColor: TColors.textwhite,
            ),
            child: Text(isCompleted ? 'Already Completed' : 'Start Quiz'),
          ),
        ],
      ),
    );
  }
}

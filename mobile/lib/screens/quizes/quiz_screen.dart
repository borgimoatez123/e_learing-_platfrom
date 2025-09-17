import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import '../../models/quiz.dart';
import '../../utils/theme/theme.dart';
import '../../utils/constants/colors.dart';
import '../../controllers/quiz_controller.dart'; // Add this import
import '../../controllers/auth_controller.dart'; // Add this import for student ID

class QuizScreen extends StatefulWidget {
  final Quiz quiz;

  const QuizScreen({Key? key, required this.quiz}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  List<String?> _selectedAnswers = [];
  List<int> _timeTaken = [];
  int? _selectedChoiceIndex;

  // Timer related variables
  Timer? _questionTimer;
  late AnimationController _timerAnimationController;
  int _remainingTime = 0;
  DateTime? _questionStartTime;

  @override
  void initState() {
    super.initState();
    // Initialize answers list with null values
    _selectedAnswers = List.filled(widget.quiz.questions.length, null);
    _timeTaken = List.filled(widget.quiz.questions.length, 0);

    // Initialize timer animation controller
    _timerAnimationController = AnimationController(
      duration: Duration(seconds: widget.quiz.questions[0].timeLimit),
      vsync: this,
    );

    _loadSavedAnswers();
    _startQuestionTimer();
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    _timerAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedAnswers() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('quiz_${widget.quiz.id}_data');
    if (savedData != null) {
      final data = json.decode(savedData);
      if (data['answers'] != null && data['times'] != null) {
        setState(() {
          _selectedAnswers = List<String?>.from(data['answers']);
          _timeTaken = List<int>.from(data['times']);
          // Set current selected choice if answer exists
          final currentAnswer = _selectedAnswers[_currentQuestionIndex];
          if (currentAnswer != null) {
            final currentQuestion =
                widget.quiz.questions[_currentQuestionIndex];
            _selectedChoiceIndex = currentQuestion.choices.indexOf(
              currentAnswer,
            );
          }
        });
      }
    }
  }

  Future<void> _saveAnswers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {'answers': _selectedAnswers, 'times': _timeTaken};
    await prefs.setString('quiz_${widget.quiz.id}_data', json.encode(data));
  }

  void _startQuestionTimer() {
    final currentQuestion = widget.quiz.questions[_currentQuestionIndex];
    _remainingTime = currentQuestion.timeLimit;
    _questionStartTime = DateTime.now();

    // Reset and start animation controller
    _timerAnimationController.duration = Duration(
      seconds: currentQuestion.timeLimit,
    );
    _timerAnimationController.reset();
    _timerAnimationController.forward();

    _questionTimer?.cancel();
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingTime--;
      });

      if (_remainingTime <= 0) {
        _handleTimeUp();
      }
    });
  }

  void _handleTimeUp() {
    _questionTimer?.cancel();

    // Record time taken
    if (_questionStartTime != null) {
      final timeTaken = DateTime.now()
          .difference(_questionStartTime!)
          .inSeconds;
      _timeTaken[_currentQuestionIndex] = timeTaken;
    }

    // If no answer selected, record as null
    if (_selectedAnswers[_currentQuestionIndex] == null) {
      _selectedAnswers[_currentQuestionIndex] = null;
    }

    _saveAnswers();

    // Auto advance to next question or show results
    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      _nextQuestion();
    } else {
      _showResults();
    }
  }

  void _selectChoice(int choiceIndex) {
    setState(() {
      _selectedChoiceIndex = choiceIndex;
      _selectedAnswers[_currentQuestionIndex] =
          widget.quiz.questions[_currentQuestionIndex].choices[choiceIndex];
    });
    _saveAnswers();
  }

  void _nextQuestion() {
    // Record time taken for current question
    if (_questionStartTime != null) {
      final timeTaken = DateTime.now()
          .difference(_questionStartTime!)
          .inSeconds;
      _timeTaken[_currentQuestionIndex] = timeTaken;
    }

    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        // Load selected choice for next question
        final currentAnswer = _selectedAnswers[_currentQuestionIndex];
        if (currentAnswer != null) {
          final currentQuestion = widget.quiz.questions[_currentQuestionIndex];
          _selectedChoiceIndex = currentQuestion.choices.indexOf(currentAnswer);
        } else {
          _selectedChoiceIndex = null;
        }
      });
      _startQuestionTimer();
    }
  }

  void _showResults() {
    _questionTimer?.cancel();
    final answeredCount = _selectedAnswers.where((a) => a != null).length;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Quiz Completed!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            Text(
              'You have completed the quiz: ${widget.quiz.title}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Answered: $answeredCount/${widget.quiz.questions.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              try {
                // 1. Read answers and times from shared preferences
                final prefs = await SharedPreferences.getInstance();
                final savedData = prefs.getString(
                  'quiz_${widget.quiz.id}_data',
                );

                List<String?> finalAnswers = _selectedAnswers;
                List<int> finalTimes = _timeTaken;

                if (savedData != null) {
                  final data = json.decode(savedData);
                  if (data['answers'] != null && data['times'] != null) {
                    finalAnswers = List<String?>.from(data['answers']);
                    finalTimes = List<int>.from(data['times']);
                  }
                }

                // 2. Calculate total time taken
                final totalTimeTaken = finalTimes.fold(
                  0,
                  (sum, time) => sum + time,
                );

                // 3. Calculate score by comparing with correct answers
                int score = 0;
                for (int i = 0; i < widget.quiz.questions.length; i++) {
                  if (i < finalAnswers.length &&
                      finalAnswers[i] != null &&
                      widget.quiz.questions[i].correctAnswer != null &&
                      finalAnswers[i] ==
                          widget.quiz.questions[i].correctAnswer) {
                    score++;
                  }
                }

                // 4. Get student ID from auth controller
                final authController = AuthController();
                final studentId = authController.currentUser?.id ?? '';

                if (studentId.isEmpty) {
                  throw Exception('Student ID not found. Please log in again.');
                }

                // 5. Submit quiz results to backend
                final quizController = QuizController();
                final result = await quizController.submitQuiz(
                  quizId: widget.quiz.id!,
                  studentId: studentId,
                  answers: finalAnswers,
                  score: score,
                  timeTaken: totalTimeTaken,
                );

                if (result['success'] == true) {
                  // 6. Clear local storage after successful submission
                  await prefs.remove('quiz_${widget.quiz.id}_data');

                  // Show success message
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Quiz submitted successfully! Score: $score/${widget.quiz.questions.length}',
                        ),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                } else {
                  // Show error message but don't clear local storage
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result['message'] ?? 'Failed to submit quiz',
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              } catch (e) {
                // Handle any errors during submission
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error submitting quiz: ${e.toString()}'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }

              // 7. Navigate back to quiz board
              if (mounted) {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to quiz board
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Back to Quizzes'),
          ),
        ],
      ),
    );
  }

  String _getButtonText() {
    if (widget.quiz.questions.length == 1) {
      return 'Submit Quiz';
    } else if (_currentQuestionIndex == widget.quiz.questions.length - 1) {
      return 'Submit Quiz';
    } else {
      return 'Next Question';
    }
  }

  void _handleButtonPress() {
    if (_selectedChoiceIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an answer before proceeding'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Record time taken for current question
    if (_questionStartTime != null) {
      final timeTaken = DateTime.now()
          .difference(_questionStartTime!)
          .inSeconds;
      _timeTaken[_currentQuestionIndex] = timeTaken;
    }

    _saveAnswers();

    if (widget.quiz.questions.length == 1 ||
        _currentQuestionIndex == widget.quiz.questions.length - 1) {
      _showResults();
    } else {
      _nextQuestion();
    }
  }

  Widget _buildTimerWidget() {
    return Container(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center, // ✅ Ensures perfect centering
        children: [
          // Circular progress indicator
          AnimatedBuilder(
            animation: _timerAnimationController,
            builder: (context, child) {
              return CircularProgressIndicator(
                value: 1.0 - _timerAnimationController.value,
                strokeWidth: 4,
                backgroundColor: Colors.white30,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _remainingTime <= 10 ? Colors.red : Colors.white,
                ),
              );
            },
          ),
          // Timer text - centered
          Text(
            '$_remainingTime',
            style: TextStyle(
              color: _remainingTime <= 10 ? Colors.red : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.quiz.questions[_currentQuestionIndex];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6A4C93), // Dark purple
              Color(0xFF9B59B6), // Medium purple
              Color(0xFFBB8FCE), // Light purple
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with timer
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.quiz.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        // Timer widget
                        _buildTimerWidget(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Progress indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Question ${_currentQuestionIndex + 1} of ${widget.quiz.questions.length}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value:
                          (_currentQuestionIndex + 1) /
                          widget.quiz.questions.length,
                      backgroundColor: Colors.white30,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Question section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Question text
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.only(bottom: 32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          currentQuestion.question,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      // Choices
                      Expanded(
                        child: ListView.builder(
                          itemCount: currentQuestion.choices.length,
                          itemBuilder: (context, index) {
                            final isSelected = _selectedChoiceIndex == index;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _selectChoice(index),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(
                                              0xFF4A148C,
                                            ), // Dark purple
                                      borderRadius: BorderRadius.circular(12),
                                      border: isSelected
                                          ? Border.all(
                                              color: const Color(0xFF4A148C),
                                              width: 3,
                                            )
                                          : null,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      currentQuestion.choices[index],
                                      style: TextStyle(
                                        color: isSelected
                                            ? const Color(0xFF4A148C)
                                            : Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleButtonPress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF4A148C),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      _getButtonText(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

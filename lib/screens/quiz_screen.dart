import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';

class QuizTakingPage extends StatefulWidget {
  final QuizModel quiz;
  final String courseId;
  const QuizTakingPage({super.key, required this.quiz, required this.courseId});

  @override
  State<QuizTakingPage> createState() => _QuizTakingPageState();
}

class _QuizTakingPageState extends State<QuizTakingPage> {
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  bool _isFinished = false;
  final List<int?> _answers = [];

  @override
  void initState() {
    super.initState();
    _answers.addAll(List.generate(widget.quiz.questions.length, (_) => null));
  }

  void _submitAnswer() async {
    if (_selectedOptionIndex == null) return;

    if (_selectedOptionIndex ==
        widget.quiz.questions[_currentQuestionIndex].correctOptionIndex) {
      _score++;
    }

    _answers[_currentQuestionIndex] = _selectedOptionIndex;

    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
      });
    } else {
      setState(() {
        _isFinished = true;
      });

      // Gamification & Progress Update
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final dbService = Provider.of<DatabaseService>(context, listen: false);
        final percentage = (_score / widget.quiz.questions.length * 100)
            .round();

        if (percentage >= 70) {
          // Award points for passing
          await dbService.addPoints(user.uid, 50);

          // Update progress (treating quiz as a completion milestone)
          // We can use a special naming convention for quiz completion in progress tracking
          await dbService.updateLessonCompletion(
            userId: user.uid,
            courseId: widget.courseId,
            sectionTitle: 'Final',
            lessonTitle: 'Quiz: ${widget.quiz.title}',
            isCompleted: true,
          );

          if (percentage == 100) {
            await dbService.awardBadge(
              user.uid,
              'Perfect Quiz: ${widget.quiz.title}',
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return _buildResultScreen();
    }

    final question = widget.quiz.questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / widget.quiz.questions.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Color(0xFF1F2022)),
        ),
        title: Text(
          widget.quiz.title,
          style: GoogleFonts.poppins(
            color: const Color(0xFF1F2022),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFFF3F4F6),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5624D0)),
            minHeight: 6,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${_currentQuestionIndex + 1} of ${widget.quiz.questions.length}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeInRight(
                    key: ValueKey(_currentQuestionIndex),
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      question.question,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2022),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(question.options.length, (index) {
                    final option = question.options[index];
                    final isSelected = _selectedOptionIndex == index;
                    return FadeInUp(
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedOptionIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF0E7FF)
                                : Colors.white,
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF5624D0)
                                  : const Color(0xFFE5E7EB),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? const Color(0xFF5624D0)
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF5624D0)
                                        : const Color(0xFFE5E7EB),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  option,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? const Color(0xFF5624D0)
                                        : const Color(0xFF1F2022),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _selectedOptionIndex == null ? null : _submitAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5624D0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _currentQuestionIndex < widget.quiz.questions.length - 1
                      ? 'Next Question'
                      : 'Finish Quiz',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (_score / widget.quiz.questions.length * 100).round();
    final isPassed = percentage >= 70;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: isPassed ? Colors.green[50] : Colors.orange[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPassed
                        ? Icons.emoji_events_rounded
                        : Icons.psychology_rounded,
                    size: 64,
                    color: isPassed ? Colors.green : Colors.orange,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeInUp(
                child: Text(
                  isPassed ? 'Congratulations!' : 'Keep Practicing!',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2022),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  'You scored $percentage% on this quiz.',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat(
                        'SCORE',
                        '$_score/${widget.quiz.questions.length}',
                      ),
                      Container(width: 1, height: 40, color: Colors.grey[300]),
                      _buildStat('STATUS', isPassed ? 'PASSED' : 'FAILED'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F2022),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Return to Course',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1F2022),
          ),
        ),
      ],
    );
  }
}

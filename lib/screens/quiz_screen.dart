import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../models/quiz.dart';

class QuizScreen extends StatefulWidget {
  final String quizId;
  const QuizScreen({super.key, required this.quizId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int score = 0;
  int? selected;
  bool _showFeedback = false;
  String _feedbackText = '';

  void _showFinalScore(BuildContext context, QuizProvider quizProvider, Quiz quiz) {
    quizProvider.saveScore(quiz.id, score, context: context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Quiz Completed!',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Your score: $score / ${quiz.questions.length}',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('OK', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = Provider.of<QuizProvider>(context);
    final quiz = quizProvider.quizzes.firstWhere(
      (q) => q.id == widget.quizId,
      orElse: () => throw Exception("Quiz not found"),
    );

    final question = quiz.questions[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.teal.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: backgroundGradient,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Progress Indicator
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.teal.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.quiz,
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'Question ${index + 1} of ${quiz.questions.length}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (index + 1) / quiz.questions.length,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark ? Colors.tealAccent : Colors.teal,
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Question Card
                Card(
                  elevation: 12,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _showFeedback
                            ? (selected == question.answerIndex
                                ? (isDark ? [Colors.green.shade800, Colors.green.shade600] : [Colors.green.shade100, Colors.white])
                                : (isDark ? [Colors.red.shade800, Colors.red.shade600] : [Colors.red.shade100, Colors.white]))
                            : (isDark ? [Colors.teal.shade800, Colors.teal.shade600] : [Colors.teal.shade100, Colors.white]),
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          _showFeedback
                              ? (selected == question.answerIndex ? Icons.check_circle : Icons.cancel)
                              : Icons.question_mark,
                          size: 48,
                          color: _showFeedback
                              ? (selected == question.answerIndex
                                  ? (isDark ? Colors.greenAccent : Colors.green)
                                  : (isDark ? Colors.redAccent : Colors.red))
                              : (isDark ? Colors.tealAccent : Colors.teal),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          question.question,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Choices
                ...List.generate(question.choices.length, (i) {
                  final isCorrect = i == question.answerIndex;
                  final isSelected = i == selected;

                  Color tileColor() {
                    if (!_showFeedback) {
                      return isDark ? Colors.white.withOpacity(0.05) : Colors.white;
                    }
                    if (isSelected && isCorrect) return Colors.green.withOpacity(0.2);
                    if (isSelected && !isCorrect) return Colors.red.withOpacity(0.2);
                    if (isCorrect) return Colors.green.withOpacity(0.1);
                    return isDark ? Colors.white.withOpacity(0.05) : Colors.white;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: tileColor(),
                        border: Border.all(
                          color: _showFeedback && isCorrect
                              ? Colors.green.withOpacity(0.5)
                              : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        title: Text(
                          question.choices[i],
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        leading: Radio<int>(
                          value: i,
                          groupValue: selected,
                          onChanged: _showFeedback ? null : (val) => setState(() => selected = val),
                          activeColor: isDark ? Colors.tealAccent : Colors.teal,
                        ),
                        trailing: _showFeedback && isCorrect
                            ? Icon(Icons.check_circle,
                                color: isDark ? Colors.greenAccent : Colors.green)
                            : null,
                      ),
                    ),
                  );
                }),

                // Feedback
                if (_showFeedback)
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [Colors.grey.shade800, Colors.grey.shade700]
                              : [Colors.white, Colors.teal.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: AnimatedOpacity(
                        opacity: 1,
                        duration: const Duration(milliseconds: 400),
                        child: Text(
                          _feedbackText,
                          style: TextStyle(
                            color: _feedbackText.startsWith("Correct")
                                ? (isDark ? Colors.greenAccent : Colors.green)
                                : (isDark ? Colors.redAccent : Colors.red),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // Submit/Next Button
                ElevatedButton.icon(
                  onPressed: selected == null
                      ? null
                      : () {
                          if (!_showFeedback) {
                            _showFeedback = true;
                            if (selected == question.answerIndex) {
                              score++;
                              _feedbackText = "Correct!";
                            } else {
                              _feedbackText =
                                  "Wrong! Correct answer: ${question.choices[question.answerIndex]}\n\n${question.explanation}";
                            }
                            setState(() {});
                          } else {
                            if (index + 1 == quiz.questions.length) {
                              _showFinalScore(context, quizProvider, quiz);
                            } else {
                              setState(() {
                                index++;
                                selected = null;
                                _showFeedback = false;
                              });
                            }
                          }
                        },
                  icon: Icon(_showFeedback
                      ? (index + 1 == quiz.questions.length ? Icons.done : Icons.arrow_forward)
                      : Icons.send),
                  label: Text(
                    _showFeedback
                        ? (index + 1 == quiz.questions.length ? "Finish Quiz" : "Next Question")
                        : "Submit Answer",
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selected == null
                        ? Colors.grey
                        : (isDark ? Colors.tealAccent : Colors.teal),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: Colors.black38,
                    minimumSize: const Size(double.infinity, 55),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
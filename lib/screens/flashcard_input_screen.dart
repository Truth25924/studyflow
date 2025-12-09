import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../models/flashcard.dart';
import 'flashcard_review_screen.dart';

class FlashcardInputScreen extends StatefulWidget {
  final String subject;
  const FlashcardInputScreen({required this.subject, super.key});

  @override
  State<FlashcardInputScreen> createState() => _FlashcardInputScreenState();
}

class _FlashcardInputScreenState extends State<FlashcardInputScreen> {
  final _questionCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.orange.shade50, Colors.white];

    return Scaffold(
      appBar: AppBar(
        title: Text('Flashcards: ${widget.subject}', style: const TextStyle(fontWeight: FontWeight.bold)),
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Add Flashcard Card
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.grey.shade800, Colors.grey.shade700]
                            : [Colors.white, Colors.orange.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.add_card,
                                color: isDark ? Colors.orangeAccent : Colors.orange,
                                size: 28),
                            const SizedBox(width: 12),
                            Text(
                              'Add Flashcard',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _questionCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Enter question...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.orangeAccent : Colors.orange,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _answerCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter answer...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.white38 : Colors.grey.shade400,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark ? Colors.orangeAccent : Colors.orange,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                          ),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (_questionCtrl.text.trim().isEmpty ||
                                _answerCtrl.text.trim().isEmpty) {
                              return;
                            }

                            final card = Flashcard(
                              id: UniqueKey().toString(),
                              question: _questionCtrl.text.trim(),
                              answer: _answerCtrl.text.trim(),
                            );

                            context
                                .read<FlashcardProvider>()
                                .addFlashcard(widget.subject, card);

                            _questionCtrl.clear();
                            _answerCtrl.clear();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Flashcard added!')),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Flashcard'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? Colors.orangeAccent : Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                            shadowColor: Colors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Review Button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            FlashcardReviewScreen(subject: widget.subject),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('Review Flashcards'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.orangeAccent : Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: Colors.black38,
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
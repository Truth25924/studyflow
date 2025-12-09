import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/flashcard_provider.dart';
import '../models/flashcard.dart';

class FlashcardReviewScreen extends StatefulWidget {
  final String subject;
  const FlashcardReviewScreen({required this.subject, super.key});

  @override
  State<FlashcardReviewScreen> createState() => _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends State<FlashcardReviewScreen>
    with SingleTickerProviderStateMixin {
  List<Flashcard> _cards = [];
  int _currentIndex = 0;
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<FlashcardProvider>();
    _cards = provider.getShuffled(widget.subject);
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFlipped) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _nextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _cards.length;
      _isFlipped = false;
      _controller.reset();
    });
  }

  void _editCurrentCard(BuildContext context) {
    final card = _cards[_currentIndex];
    final questionCtrl = TextEditingController(text: card.question);
    final answerCtrl = TextEditingController(text: card.answer);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit Flashcard', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        backgroundColor: isDark ? Colors.grey.shade800 : Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: questionCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Question',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: answerCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Answer',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedCard = Flashcard(
                id: card.id,
                question: questionCtrl.text.trim(),
                answer: answerCtrl.text.trim(),
              );
              context.read<FlashcardProvider>().updateFlashcard(widget.subject, updatedCard);
              // Update the local list
              setState(() {
                _cards[_currentIndex] = updatedCard;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Flashcard updated!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.orangeAccent : Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? [Colors.grey.shade900, Colors.grey.shade800]
        : [Colors.orange.shade50, Colors.white];

    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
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
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 80, color: Colors.grey),
                SizedBox(height: 20),
                Text(
                  'No flashcards yet.\nAdd some flashcards first!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = _cards[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.subject} Review', style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: isDark ? Colors.white70 : Colors.black54),
            onPressed: () => _editCurrentCard(context),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Flashcard'),
                  content: const Text('Are you sure you want to delete this flashcard?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        final cardId = _cards[_currentIndex].id;
                        context.read<FlashcardProvider>().deleteFlashcard(widget.subject, cardId);
                        setState(() {
                          _cards.removeAt(_currentIndex);
                          if (_cards.isEmpty) {
                            Navigator.pop(context);
                            return;
                          }
                          if (_currentIndex >= _cards.length) {
                            _currentIndex = _cards.length - 1;
                          }
                          _isFlipped = false;
                          _controller.reset();
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Flashcard deleted')),
                        );
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.shuffle, color: isDark ? Colors.white70 : Colors.black54),
            onPressed: () {
              setState(() {
                final provider = context.read<FlashcardProvider>();
                _cards = provider.getShuffled(widget.subject);
                _currentIndex = 0;
                _isFlipped = false;
                _controller.reset();
              });
            },
          ),
        ],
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
          child: Column(
            children: [
              // Progress indicator
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Card ${_currentIndex + 1} of ${_cards.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (_currentIndex + 1) / _cards.length,
                      backgroundColor: isDark ? Colors.white24 : Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? Colors.orangeAccent : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),

              // Flashcard
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _flipCard,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (_, child) {
                        final angle = _animation.value * 3.14159;
                        return Transform(
                          transform: Matrix4.rotationY(angle),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            margin: const EdgeInsets.all(24),
                            height: 320,
                            width: double.infinity,
                            constraints: const BoxConstraints(maxWidth: 400),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: _isFlipped
                                    ? (isDark
                                        ? [Colors.green.shade800, Colors.green.shade600]
                                        : [Colors.green.shade100, Colors.white])
                                    : (isDark
                                        ? [Colors.orange.shade800, Colors.orange.shade600]
                                        : [Colors.orange.shade100, Colors.white]),
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 20,
                                  color: _isFlipped
                                      ? Colors.green.withOpacity(0.3)
                                      : Colors.orange.withOpacity(0.3),
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Transform(
                                transform: Matrix4.rotationY(angle < 1.57 ? 0 : 3.14159),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isFlipped ? Icons.check_circle : Icons.question_mark,
                                      size: 48,
                                      color: _isFlipped
                                          ? (isDark ? Colors.greenAccent : Colors.green)
                                          : (isDark ? Colors.orangeAccent : Colors.orange),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      _isFlipped ? card.answer : card.question,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      _isFlipped ? 'Tap to see question' : 'Tap to reveal answer',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isDark ? Colors.white70 : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _currentIndex > 0 ? () => setState(() => _currentIndex--) : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentIndex > 0
                            ? (isDark ? Colors.orangeAccent : Colors.orange)
                            : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton.icon(
                      onPressed: _nextCard,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? Colors.orangeAccent : Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
            ],
          ),
        ),
      ),
    );
  }
}
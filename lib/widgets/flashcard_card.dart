import 'package:flutter/material.dart';
import '../models/flashcard.dart';

class FlashcardWidget extends StatefulWidget {
  final Flashcard flashcard;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const FlashcardWidget({
    required this.flashcard,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget> {
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: GestureDetector(
          onTap: () => setState(() => _showAnswer = !_showAnswer),
          child: Text(
            _showAnswer ? widget.flashcard.answer : widget.flashcard.question,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.onEdit != null)
              IconButton(icon: const Icon(Icons.edit), onPressed: widget.onEdit),
            if (widget.onDelete != null)
              IconButton(icon: const Icon(Icons.delete), onPressed: widget.onDelete),
          ],
        ),
      ),
    );
  }
}
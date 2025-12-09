class Flashcard {
  final String id;
  final String question;
  final String answer;

  Flashcard({required this.id, required this.question, required this.answer});

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
      };

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        id: json['id'] ?? '',
        question: json['question'],
        answer: json['answer'],
      );
}

class FlashcardSubject {
  final String subject;
  final List<Flashcard> cards;

  FlashcardSubject({required this.subject, required this.cards});

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'cards': cards.map((c) => c.toJson()).toList(),
      };

  factory FlashcardSubject.fromJson(Map<String, dynamic> json) =>
      FlashcardSubject(
        subject: json['subject'],
        cards: (json['cards'] as List)
            .map((c) => Flashcard.fromJson(c))
            .toList(),
      );
}
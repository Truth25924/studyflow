class Quiz {
  final String id;
  final String title;
  final String subject;
  final List<Question> questions;

  Quiz({
    required this.id,
    required this.title,
    required this.subject,
    required this.questions,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'questions': questions.map((q) => q.toJson()).toList(),
      };

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'],
        title: json['title'],
        subject: json['subject'],
        questions: (json['questions'] as List)
            .map((q) => Question.fromJson(q))
            .toList(),
      );
}

class Question {
  final String id;
  final String question;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  Question({
    required this.id,
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'choices': choices,
        'answerIndex': answerIndex,
        'explanation': explanation,
      };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'],
        question: json['question'],
        choices: List<String>.from(json['choices']),
        answerIndex: json['answerIndex'],
        explanation: json['explanation'],
      );
}
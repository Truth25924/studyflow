enum Priority { low, medium, high }

class Schedule {
  final String id;
  final String title;
  final String subject;
  final DateTime scheduledAt;
  final Priority priority; 

  Schedule({
    required this.id,
    required this.title,
    required this.subject,
    required this.scheduledAt,
    this.priority = Priority.medium, 
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'scheduledAt': scheduledAt.toIso8601String(),
        'priority': priority.index,
      };

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'],
      title: json['title'],
      subject: json['subject'],
      scheduledAt: DateTime.parse(json['scheduledAt']),
      priority: Priority.values[json['priority']],
    );
  }
}
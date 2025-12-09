import 'package:uuid/uuid.dart';

class StudyLog {
  final String id;
  final String note;
  final int minutes;
  final DateTime createdAt;

  StudyLog({
    required this.id,
    required this.note,
    required this.minutes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'note': note,
        'minutes': minutes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudyLog.fromJson(Map<String, dynamic> json) => StudyLog(
        id: json['id'],
        note: json['note'],
        minutes: json['minutes'],
        createdAt: DateTime.parse(json['createdAt']),
      );

  factory StudyLog.create({required String note, required int minutes}) =>
      StudyLog(
        id: const Uuid().v4(),
        note: note,
        minutes: minutes,
        createdAt: DateTime.now(),
      );
}
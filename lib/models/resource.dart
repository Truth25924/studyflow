class ResourceItem {
  final String id;
  final String title;
  final String description;
  final String url;
  final String subject;
  final DateTime createdAt;

  ResourceItem({
    required this.id,
    required this.title,
    required this.description,
    this.url = '',
    this.subject = '',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'url': url,
        'subject': subject,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ResourceItem.fromJson(Map<String, dynamic> j) => ResourceItem(
        id: j['id'],
        title: j['title'],
        description: j['description'],
        url: j['url'] ?? '',
        subject: j['subject'] ?? '',
        createdAt: DateTime.parse(j['createdAt']),
      );
}
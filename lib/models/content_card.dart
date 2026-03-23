class ContentCard {
  final String id;
  final String title;
  final String body;
  final String category;
  final int readingTimeMinutes;

  ContentCard({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.readingTimeMinutes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'category': category,
      'readingTimeMinutes': readingTimeMinutes,
    };
  }

  factory ContentCard.fromJson(Map<String, dynamic> json) {
    return ContentCard(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      category: json['category'] as String,
      readingTimeMinutes: json['readingTimeMinutes'] as int,
    );
  }
}

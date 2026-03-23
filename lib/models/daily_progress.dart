class DailyProgress {
  final DateTime date; // Store with time at 00:00:00 for the specific day
  final int targetMl;
  final int consumedMl;
  final bool completed;

  DailyProgress({
    required this.date,
    required this.targetMl,
    required this.consumedMl,
    required this.completed,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'targetMl': targetMl,
      'consumedMl': consumedMl,
      'completed': completed,
    };
  }

  factory DailyProgress.fromJson(Map<String, dynamic> json) {
    return DailyProgress(
      date: DateTime.parse(json['date'] as String),
      targetMl: json['targetMl'] as int,
      consumedMl: json['consumedMl'] as int,
      completed: json['completed'] as bool,
    );
  }

  DailyProgress copyWith({
    DateTime? date,
    int? targetMl,
    int? consumedMl,
    bool? completed,
  }) {
    return DailyProgress(
      date: date ?? this.date,
      targetMl: targetMl ?? this.targetMl,
      consumedMl: consumedMl ?? this.consumedMl,
      completed: completed ?? this.completed,
    );
  }
}

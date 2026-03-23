class WaterLog {
  final String id;
  final int amountMl;
  final DateTime timestamp;
  final String sourceType; // quick-add, custom, reminder action

  WaterLog({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    required this.sourceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amountMl': amountMl,
      'timestamp': timestamp.toIso8601String(),
      'sourceType': sourceType,
    };
  }

  factory WaterLog.fromJson(Map<String, dynamic> json) {
    return WaterLog(
      id: json['id'] as String,
      amountMl: json['amountMl'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sourceType: json['sourceType'] as String,
    );
  }
}

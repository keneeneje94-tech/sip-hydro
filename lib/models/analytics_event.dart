class AnalyticsEvent {
  final String eventName;
  final DateTime timestamp;
  final Map<String, dynamic> properties;

  AnalyticsEvent({
    required this.eventName,
    required this.timestamp,
    final Map<String, dynamic>? properties,
  }) : properties = properties ?? {};

  Map<String, dynamic> toJson() {
    return {
      'eventName': eventName,
      'timestamp': timestamp.toIso8601String(),
      'properties': properties,
    };
  }

  factory AnalyticsEvent.fromJson(Map<String, dynamic> json) {
    return AnalyticsEvent(
      eventName: json['eventName'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      properties: json['properties'] as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'AnalyticsEvent[$eventName] at $timestamp: $properties';
  }
}

class ReminderSettings {
  final bool enabled;
  final String wakeTime;
  final String sleepTime;
  final String reminderStyle; // gentle, motivating, direct
  final List<int> snoozeMinutesOptions;
  final List<String> generatedReminderTimes;

  ReminderSettings({
    required this.enabled,
    required this.wakeTime,
    required this.sleepTime,
    required this.reminderStyle,
    required this.snoozeMinutesOptions,
    required this.generatedReminderTimes,
  });

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'wakeTime': wakeTime,
      'sleepTime': sleepTime,
      'reminderStyle': reminderStyle,
      'snoozeMinutesOptions': snoozeMinutesOptions,
      'generatedReminderTimes': generatedReminderTimes,
    };
  }

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      enabled: json['enabled'] as bool,
      wakeTime: json['wakeTime'] as String,
      sleepTime: json['sleepTime'] as String,
      reminderStyle: json['reminderStyle'] as String,
      snoozeMinutesOptions: List<int>.from(json['snoozeMinutesOptions'] as List),
      generatedReminderTimes: List<String>.from(json['generatedReminderTimes'] as List),
    );
  }

  ReminderSettings copyWith({
    bool? enabled,
    String? wakeTime,
    String? sleepTime,
    String? reminderStyle,
    List<int>? snoozeMinutesOptions,
    List<String>? generatedReminderTimes,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      wakeTime: wakeTime ?? this.wakeTime,
      sleepTime: sleepTime ?? this.sleepTime,
      reminderStyle: reminderStyle ?? this.reminderStyle,
      snoozeMinutesOptions: snoozeMinutesOptions ?? this.snoozeMinutesOptions,
      generatedReminderTimes: generatedReminderTimes ?? this.generatedReminderTimes,
    );
  }
}

class UserProfile {
  final String id;
  final String ageRange;
  final String sex;
  final double weight;
  final String activityLevel;
  final String climatePreference;
  final String wakeTime;
  final String sleepTime;
  final String preferredUnit;
  final int dailyTargetMl;
  final bool manualTargetOverride;

  UserProfile({
    required this.id,
    required this.ageRange,
    required this.sex,
    required this.weight,
    required this.activityLevel,
    required this.climatePreference,
    required this.wakeTime,
    required this.sleepTime,
    required this.preferredUnit,
    required this.dailyTargetMl,
    required this.manualTargetOverride,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ageRange': ageRange,
      'sex': sex,
      'weight': weight,
      'activityLevel': activityLevel,
      'climatePreference': climatePreference,
      'wakeTime': wakeTime,
      'sleepTime': sleepTime,
      'preferredUnit': preferredUnit,
      'dailyTargetMl': dailyTargetMl,
      'manualTargetOverride': manualTargetOverride,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      ageRange: json['ageRange'] as String,
      sex: json['sex'] as String,
      weight: (json['weight'] as num).toDouble(),
      activityLevel: json['activityLevel'] as String,
      climatePreference: json['climatePreference'] as String,
      wakeTime: json['wakeTime'] as String,
      sleepTime: json['sleepTime'] as String,
      preferredUnit: json['preferredUnit'] as String,
      dailyTargetMl: json['dailyTargetMl'] as int,
      manualTargetOverride: json['manualTargetOverride'] as bool,
    );
  }

  UserProfile copyWith({
    String? id,
    String? ageRange,
    String? sex,
    double? weight,
    String? activityLevel,
    String? climatePreference,
    String? wakeTime,
    String? sleepTime,
    String? preferredUnit,
    int? dailyTargetMl,
    bool? manualTargetOverride,
  }) {
    return UserProfile(
      id: id ?? this.id,
      ageRange: ageRange ?? this.ageRange,
      sex: sex ?? this.sex,
      weight: weight ?? this.weight,
      activityLevel: activityLevel ?? this.activityLevel,
      climatePreference: climatePreference ?? this.climatePreference,
      wakeTime: wakeTime ?? this.wakeTime,
      sleepTime: sleepTime ?? this.sleepTime,
      preferredUnit: preferredUnit ?? this.preferredUnit,
      dailyTargetMl: dailyTargetMl ?? this.dailyTargetMl,
      manualTargetOverride: manualTargetOverride ?? this.manualTargetOverride,
    );
  }
}

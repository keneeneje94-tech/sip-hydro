import 'package:flutter/foundation.dart';

abstract class AnalyticsService {
  void logEvent(String name, {Map<String, dynamic>? parameters});
}

class DebugAnalyticsService implements AnalyticsService {
  @override
  void logEvent(String name, {Map<String, dynamic>? parameters}) {
    if (kDebugMode) {
      print(' [ANALYTICS] Event: $name | Params: $parameters');
    }
  }
}

// Event Names as requested
class SipHydroEvents {
  static const String onboardingStarted = 'onboarding_started';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String targetGenerated = 'target_generated';
  static const String targetEdited = 'target_edited';
  static const String remindersEnabled = 'reminders_enabled';
  static const String reminderOpened = 'reminder_opened';
  static const String reminderSnoozed = 'reminder_snoozed';
  static const String waterLogged = 'water_logged';
  static const String customWaterLogged = 'custom_water_logged';
  static const String dailyGoalCompleted = 'daily_goal_completed';
  static const String streakStarted = 'streak_started';
  static const String learnCardOpened = 'learn_card_opened';
  static const String settingsUpdated = 'settings_updated';
}

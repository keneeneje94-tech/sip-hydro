class SipHydroIntents {
  static const String logWater = 'com.siphydro.intent.LOG_WATER';
  static const String viewGoal = 'com.siphydro.intent.VIEW_GOAL';
}

abstract class VoiceShortcutAdapter {
  Future<void> registerShortcuts();
  Future<void> handleShortcutIntent(String intentName, Map<String, dynamic> params);
}

class SiriShortcutAdapter implements VoiceShortcutAdapter {
  @override
  Future<void> registerShortcuts() async {
    // iOS App Intents: Define 'SipHydroLogWaterIntent'
    // This usually involves native Swift code, but we define the bridge here.
  }

  @override
  Future<void> handleShortcutIntent(String intentName, Map<String, dynamic> params) async {
    if (intentName == SipHydroIntents.logWater) {
      final int? amount = params['amount'] as int?;
      // Bridge to AppState via a callback
    }
  }
}

class GoogleAssistantAdapter implements VoiceShortcutAdapter {
  @override
  Future<void> registerShortcuts() async {
    // Android App Actions: Define 'actions.intent.LOG_DRINK'
    // Requires shortcuts.xml and potentially Hilt/Assistant SDK bridges.
  }

  @override
  Future<void> handleShortcutIntent(String intentName, Map<String, dynamic> params) async {
    // Logic for Assistant voice triggers
  }
}

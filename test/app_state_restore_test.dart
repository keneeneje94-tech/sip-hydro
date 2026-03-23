import 'package:flutter_test/flutter_test.dart';
import 'package:sip_hydro/services/app_state.dart';
import 'package:sip_hydro/services/storage_service.dart';
import 'package:sip_hydro/models/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppState Tests', () {
    late AppState appState;
    late StorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = await StorageService.init();
      appState = AppState(storage);
    });

    test('Initial state should be loading and then not loading', () async {
      expect(appState.isLoading, true);
      await Future.delayed(Duration.zero);
      expect(appState.isLoading, false);
      expect(appState.isFirstLaunch, true);
    });

    test('Saving profile updates state and persists', () async {
      final profile = UserProfile(
        id: 'user1',
        ageRange: '25-34',
        sex: 'male',
        weight: 70.0,
        activityLevel: 'moderate',
        climatePreference: 'normal',
        wakeTime: '07:00',
        sleepTime: '23:00',
        preferredUnit: 'ml',
        dailyTargetMl: 2500,
        manualTargetOverride: false,
      );

      await appState.saveProfile(profile);
      expect(appState.userProfile, profile);
      expect(appState.isFirstLaunch, false);
      
      // Verify storage
      final storedProfile = storage.getUserProfile();
      expect(storedProfile?.id, 'user1');
    });

    test('calculateSuggestedTarget logic', () {
      final target = appState.calculateSuggestedTarget(70.0, 'moderate', 'normal');
      // 70 * 35 = 2450
      expect(target, 2450);

      final hotTarget = appState.calculateSuggestedTarget(70.0, 'moderate', 'hot');
      // 2450 + 500 = 2950
      expect(hotTarget, 2950);
    });

    test('addWaterLog updates state', () async {
      await appState.addWaterLog(250, 'quick-add');
      expect(appState.waterLogs.length, 1);
      expect(appState.waterLogs.first.amountMl, 250);
    });
  });
}

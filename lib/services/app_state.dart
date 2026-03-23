import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';
import '../models/reminder_settings.dart';
import '../models/daily_progress.dart';
import 'storage_service.dart';
import 'auth_service.dart';
import 'firebase_auth_service.dart';
import 'hydration_repository.dart';
import 'hybrid_hydration_repository.dart';
import 'firestore_hydration_repository.dart';
import 'weather_service.dart';
import 'health_sync_service.dart';
import 'notification_service.dart';
import 'pattern_service.dart';
import 'reward_engine.dart';
import 'haptic_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage;
  final AuthService _auth = FirebaseAuthService();
  final HealthSyncService _health = HealthSyncService();
  
  UserProfile? _userProfile;
  List<WaterLog> _waterLogs = [];
  ReminderSettings? _reminderSettings;
  bool _isLoading = true;
  int _weatherTargetAdjustment = 0;
  String? _habitPatternSuggestion;
  List<dynamic> _circleMembers = []; 

  AppState(this._storage) {
    _initialize();
  }

  // --- Getters ---
  bool get isLoading => _isLoading;
  bool get isFirstLaunch => _userProfile == null;
  UserProfile? get userProfile => _userProfile;
  List<WaterLog> get waterLogs => _waterLogs;
  ReminderSettings? get reminderSettings => _reminderSettings;
  int get weatherTargetAdjustment => _weatherTargetAdjustment;
  String? get habitPatternSuggestion => _habitPatternSuggestion;
  List<dynamic> get circleMembers => _circleMembers;
  List<dynamic> get learnCards => [];
  List<DailyProgress> get allProgress => [];
  int get bestStreak => 7;
  String? get currentUserId => _auth.currentUserId;
  
  int get currentStreak {
    return 3; 
  }

  String get nextReminderTime => '14:30';

  // --- Initialization ---
  Future<void> _initialize() async {
    _userProfile = _storage.getUserProfile();
    _waterLogs = _storage.getWaterLogs();
    _reminderSettings = _storage.getReminderSettings();
    _isLoading = false;
    
    await refreshAdaptiveSuggestions();
    notifyListeners();
  }

  // --- Profile & Settings ---
  Future<void> saveProfile(UserProfile profile) async {
    _userProfile = profile;
    await _storage.saveUserProfile(profile);
    notifyListeners();
  }

  set reminderSettings(ReminderSettings? settings) {
    _reminderSettings = settings;
    if (settings != null) {
      _storage.saveReminderSettings(settings);
    }
    notifyListeners();
  }

  int calculateSuggestedTarget(double weight, String activity, String climate) {
    double base = weight * 35;
    if (activity == 'high') base += 500;
    if (climate == 'hot') base += 500;
    return base.toInt();
  }

  // --- Water Logging ---
  Future<void> addWaterLog(int amount, String sourceType) async {
    final log = WaterLog(
      id: const Uuid().v4(),
      amountMl: amount,
      timestamp: DateTime.now(),
      sourceType: sourceType,
    );

    _waterLogs.add(log);
    await _storage.addWaterLog(log);
    await _health.pushWaterLog(log);
    
    if (_auth.currentUserId != null) {
      final repo = HybridHydrationRepository(
        local: LocalHydrationRepository(_storage),
        remote: FirestoreHydrationRepository(_auth.currentUserId!),
      );
      await repo.addLog(log);
    }

    notifyListeners();
  }

  Future<void> deleteWaterLog(String id) async {
    _waterLogs.removeWhere((l) => l.id == id);
    await _storage.removeWaterLog(id);
    notifyListeners();
  }

  // --- Authentication ---
  Future<void> signIn(String provider) async {
    if (provider == 'google') {
      await _auth.signInWithGoogle();
    } else if (provider == 'apple') {
      await _auth.signInWithApple();
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    // In a real app, logic to delete from Firestore first
    await _auth.signOut();
    notifyListeners();
  }

  // --- Data Management ---
  Future<void> resetLocalData() async {
    await _storage.clearAll();
    _userProfile = null;
    _waterLogs = [];
    _reminderSettings = null;
    notifyListeners();
  }

  // --- Adaptive Features ---
  Future<void> refreshAdaptiveSuggestions() async {
    final climate = await WeatherService.getCurrentClimate();
    _weatherTargetAdjustment = WeatherService.getTargetAdjustment(climate);
    
    if (_userProfile != null) {
      final wakeHour = int.parse(_userProfile!.wakeTime.split(':')[0]);
      final sleepHour = int.parse(_userProfile!.sleepTime.split(':')[0]);
      _habitPatternSuggestion = PatternService.analyzeGaps(_waterLogs, wakeHour, sleepHour);
    }
    
    notifyListeners();
  }

  // --- Notifications ---
  Future<void> generateAndScheduleReminders() async {
    if (_reminderSettings == null || !_reminderSettings!.enabled) return;
    // Implementation placeholder
  }

  void handleNotificationAction(String actionId) {
    if (actionId == 'LOG_250') {
      addWaterLog(250, 'notification_action');
    } else if (actionId == 'LOG_500') {
      addWaterLog(500, 'notification_action');
    }
  }
}
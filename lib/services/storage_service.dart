import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';
import '../models/reminder_settings.dart';
import '../models/daily_progress.dart';

class StorageService {
  static const String _keyUserProfile = 'USER_PROFILE';
  static const String _keyWaterLogs = 'WATER_LOGS';
  static const String _keyReminderSettings = 'REMINDER_SETTINGS';
  static const String _keyDailyProgress = 'DAILY_PROGRESS';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- User Profile ---

  UserProfile? getUserProfile() {
    final data = _prefs.getString(_keyUserProfile);
    if (data == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(data));
    } catch (e) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(_keyUserProfile, jsonEncode(profile.toJson()));
  }

  // --- Water Logs ---

  List<WaterLog> getWaterLogs() {
    final dataList = _prefs.getStringList(_keyWaterLogs) ?? [];
    return dataList.map((data) {
      return WaterLog.fromJson(jsonDecode(data));
    }).toList();
  }

  Future<void> saveWaterLogs(List<WaterLog> logs) async {
    final dataList = logs.map((log) => jsonEncode(log.toJson())).toList();
    await _prefs.setStringList(_keyWaterLogs, dataList);
  }

  Future<void> addWaterLog(WaterLog log) async {
    final logs = getWaterLogs();
    logs.add(log);
    await saveWaterLogs(logs);
  }

  Future<void> removeWaterLog(String id) async {
    final logs = getWaterLogs();
    logs.removeWhere((log) => log.id == id);
    await saveWaterLogs(logs);
  }

  // --- Reminder Settings ---

  ReminderSettings? getReminderSettings() {
    final data = _prefs.getString(_keyReminderSettings);
    if (data == null) return null;
    try {
      return ReminderSettings.fromJson(jsonDecode(data));
    } catch (e) {
      return null;
    }
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await _prefs.setString(_keyReminderSettings, jsonEncode(settings.toJson()));
  }

  // --- Daily Progress ---

  List<DailyProgress> getAllDailyProgress() {
    final dataList = _prefs.getStringList(_keyDailyProgress) ?? [];
    return dataList.map((data) {
      return DailyProgress.fromJson(jsonDecode(data));
    }).toList();
  }

  DailyProgress? getDailyProgress(DateTime date) {
    final all = getAllDailyProgress();
    // Normalize date to ignoring time
    final normalizedDate = DateTime(date.year, date.month, date.day);
    try {
      return all.firstWhere((p) {
        final d = p.date;
        return d.year == normalizedDate.year &&
               d.month == normalizedDate.month &&
               d.day == normalizedDate.day;
      });
    } catch (e) {
      return null;
    }
  }

  Future<void> saveAllDailyProgress(List<DailyProgress> progressList) async {
    final dataList = progressList.map((p) => jsonEncode(p.toJson())).toList();
    await _prefs.setStringList(_keyDailyProgress, dataList);
  }

  Future<void> saveDailyProgress(DailyProgress progress) async {
    final all = getAllDailyProgress();
    final normalizedDate = DateTime(progress.date.year, progress.date.month, progress.date.day);
    
    final index = all.indexWhere((p) {
      final d = p.date;
      return d.year == normalizedDate.year &&
             d.month == normalizedDate.month &&
             d.day == normalizedDate.day;
    });

    if (index >= 0) {
      all[index] = progress;
    } else {
      all.add(progress);
    }
    await saveAllDailyProgress(all);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}

import '../models/water_log.dart';
import '../models/daily_progress.dart';

abstract class HydrationRepository {
  Future<List<WaterLog>> getLogs();
  Future<void> addLog(WaterLog log);
  Future<void> deleteLog(String id);
  Future<List<DailyProgress>> getHistory();
  Future<void> saveProgress(DailyProgress progress);
}

// Current Local implementation using StorageService
class LocalHydrationRepository implements HydrationRepository {
  final dynamic _storage; // Reference to StorageService

  LocalHydrationRepository(this._storage);

  @override
  Future<List<WaterLog>> getLogs() async => _storage.getWaterLogs();

  @override
  Future<void> addLog(WaterLog log) async {
    final logs = _storage.getWaterLogs();
    logs.add(log);
    await _storage.saveWaterLogs(logs);
  }

  @override
  Future<void> deleteLog(String id) async {
    await _storage.removeWaterLog(id);
  }

  @override
  Future<List<DailyProgress>> getHistory() async => _storage.getAllDailyProgress();

  @override
  Future<void> saveProgress(DailyProgress progress) async {
    await _storage.saveDailyProgress(progress);
  }
}

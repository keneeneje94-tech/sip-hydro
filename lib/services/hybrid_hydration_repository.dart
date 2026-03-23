import '../models/water_log.dart';
import '../models/daily_progress.dart';
import 'hydration_repository.dart';
import 'firestore_hydration_repository.dart';
import '../utils/retry_util.dart';

class HybridHydrationRepository implements HydrationRepository {
  final HydrationRepository local;
  final FirestoreHydrationRepository? remote;

  HybridHydrationRepository({required this.local, this.remote});

  @override
  Future<void> addLog(WaterLog log) async {
    await local.addLog(log);
    if (remote != null) {
      await RetryUtil.retry(() => remote!.addLog(log));
    }
  }

  @override
  Future<void> deleteLog(String id) async {
    await local.deleteLog(id);
    if (remote != null) {
      await RetryUtil.retry(() => remote!.deleteLog(id));
    }
  }

  @override
  Future<List<WaterLog>> getLogs() async {
    // Primarily local for speed, sync logic handles the rest
    return await local.getLogs();
  }

  @override
  Future<List<DailyProgress>> getHistory() async {
    return await local.getHistory();
  }

  @override
  Future<void> saveProgress(DailyProgress progress) async {
    await local.saveProgress(progress);
    if (remote != null) {
      await RetryUtil.retry(() => remote!.saveProgress(progress));
    }
  }
}

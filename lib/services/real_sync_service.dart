import '../models/water_log.dart';
import '../models/daily_progress.dart';
import 'hydration_repository.dart';
import 'hybrid_hydration_repository.dart';
import 'sync_service.dart';
import '../utils/retry_util.dart';

class RealSyncService implements SyncService {
  @override
  Future<void> syncData(String userId, HydrationRepository repo) async {
    if (repo is! HybridHydrationRepository || repo.remote == null) {
      print('RealSync: Skipping sync - require HybridRepository with remote.');
      return;
    }

    final local = repo.local;
    final remote = repo.remote!;

    print('RealSync: Starting delta sync for user $userId');
    
    try {
      // 1. Delta Sync Logs (Local -> Remote)
      final localLogs = await local.getLogs();
      final remoteLogs = await RetryUtil.retry(() => remote.getLogs());
      
      final remoteIds = remoteLogs.map((l) => l.id).toSet();
      final missingOnRemote = localLogs.where((l) => !remoteIds.contains(l.id)).toList();

      if (missingOnRemote.isNotEmpty) {
        print('RealSync: Pushing ${missingOnRemote.length} local logs to remote');
        for (var log in missingOnRemote) {
          await RetryUtil.retry(() => remote.addLog(log));
        }
      }

      // 2. History Backfill (Remote -> Local)
      final remoteHistory = await RetryUtil.retry(() => remote.getHistory());
      final localHistory = await local.getHistory();
      
      final localDates = localHistory.map((p) => p.date.toIso8601String().split('T')[0]).toSet();
      final missingOnLocal = remoteHistory.where((p) => !localDates.contains(p.date.toIso8601String().split('T')[0])).toList();

      if (missingOnLocal.isNotEmpty) {
        print('RealSync: Pulling ${missingOnLocal.length} history records from remote');
        for (var progress in missingOnLocal) {
          // Limit backfill to 30 days for performance in v1
          if (DateTime.now().difference(progress.date).inDays <= 30) {
            await local.saveProgress(progress);
          }
        }
      }

      print('RealSync: Sync completed successfully');
    } catch (e) {
      print('RealSync Error: $e');
      rethrow;
    }
  }
}

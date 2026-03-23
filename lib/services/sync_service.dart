import '../models/water_log.dart';
import '../models/daily_progress.dart';
import 'hydration_repository.dart';

abstract class SyncService {
  Future<void> syncData(String userId, HydrationRepository localRepo);
}

class QuietSyncService implements SyncService {
  @override
  Future<void> syncData(String userId, HydrationRepository localRepo) async {
    // Logic: Compare local timestamps with remote (mocked)
    // For MVP, we just log that we are syncing.
    print('QuietSync: Syncing data for user $userId');
  }
}

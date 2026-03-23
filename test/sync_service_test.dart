import 'package:flutter_test/flutter_test.dart';
import 'package:sip_hydro/services/real_sync_service.dart';
import 'package:sip_hydro/services/hydration_repository.dart';
import 'package:sip_hydro/services/hybrid_hydration_repository.dart';
import 'package:sip_hydro/services/firestore_hydration_repository.dart';
import 'package:sip_hydro/models/water_log.dart';
import 'package:sip_hydro/models/daily_progress.dart';

class MockLocalRepository implements HydrationRepository {
  List<WaterLog> logs = [];
  List<DailyProgress> history = [];
  int addLogCount = 0;
  int saveProgressCount = 0;

  @override
  Future<void> addLog(WaterLog log) async { logs.add(log); addLogCount++; }
  @override
  Future<void> deleteLog(String id) async {}
  @override
  Future<List<DailyProgress>> getHistory() async => history;
  @override
  Future<List<WaterLog>> getLogs() async => logs;
  @override
  Future<void> saveProgress(DailyProgress progress) async { history.add(progress); saveProgressCount++; }
}

class MockRemoteRepository extends FirestoreHydrationRepository {
  List<WaterLog> logs = [];
  List<DailyProgress> history = [];
  int addLogCount = 0;

  MockRemoteRepository() : super('test-user');

  @override
  Future<void> addLog(WaterLog log) async { logs.add(log); addLogCount++; }
  @override
  Future<List<WaterLog>> getLogs() async => logs;
  @override
  Future<List<DailyProgress>> getHistory() async => history;
  @override
  Future<void> saveProgress(DailyProgress progress) async { history.add(progress); }
}

void main() {
  test('RealSyncService performs Delta Sync (pushes only missing logs)', () async {
    final local = MockLocalRepository();
    final remote = MockRemoteRepository();
    
    // Local has 2 logs, Remote has 1 of them
    final log1 = WaterLog(id: '1', amountMl: 250, timestamp: DateTime.now(), sourceType: 'm');
    final log2 = WaterLog(id: '2', amountMl: 500, timestamp: DateTime.now(), sourceType: 'm');
    
    local.logs = [log1, log2];
    remote.logs = [log1];

    final hybrid = HybridHydrationRepository(local: local, remote: remote);
    final syncService = RealSyncService();
    
    await syncService.syncData('test-user', hybrid);

    // Should only have pushed log2
    expect(remote.logs.length, 2);
    expect(remote.addLogCount, 1);
  });

  test('RealSyncService performs History Backfill (pulls missing history)', () async {
    final local = MockLocalRepository();
    final remote = MockRemoteRepository();
    
    final p1 = DailyProgress(date: DateTime.now().subtract(const Duration(days: 1)), targetMl: 2000, consumedMl: 2000, completed: true);
    remote.history = [p1];

    final hybrid = HybridHydrationRepository(local: local, remote: remote);
    final syncService = RealSyncService();
    
    await syncService.syncData('test-user', hybrid);

    expect(local.history.length, 1);
    expect(local.history.first.date.day, p1.date.day);
  });
}

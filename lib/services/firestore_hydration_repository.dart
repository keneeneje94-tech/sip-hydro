import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/water_log.dart';
import '../models/daily_progress.dart';
import 'hydration_repository.dart';

class FirestoreHydrationRepository implements HydrationRepository {
  final String userId;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirestoreHydrationRepository(this.userId);

  CollectionReference get _logRef => 
      _firestore.collection('users').doc(userId).collection('water_logs');

  CollectionReference get _progressRef => 
      _firestore.collection('users').doc(userId).collection('daily_progress');

  @override
  Future<void> addLog(WaterLog log) async {
    await _logRef.doc(log.id).set(log.toJson());
  }

  @override
  Future<void> deleteLog(String id) async {
    await _logRef.doc(id).delete();
  }

  @override
  Future<List<WaterLog>> getLogs() async {
    final snapshot = await _logRef.orderBy('timestamp', descending: true).get();
    return snapshot.docs
        .map((doc) => WaterLog.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<DailyProgress>> getHistory() async {
    final snapshot = await _progressRef.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => DailyProgress.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveProgress(DailyProgress progress) async {
    final dateStr = progress.date.toIso8601String().split('T')[0];
    await _progressRef.doc(dateStr).set(progress.toJson());
  }
}

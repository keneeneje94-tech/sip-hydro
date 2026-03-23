import 'package:health/health.dart';
import 'package:logger/logger.dart';
import '../models/water_log.dart';

class HealthSyncService {
  final _logger = Logger();
  final _health = Health();
  
  // We only care about water intake
  final List<HealthDataType> _types = [HealthDataType.WATER];
  
  // Permissions for both platforms
  final List<HealthDataAccess> _permissions = [HealthDataAccess.READ_WRITE];

  Future<bool> requestPermissions() async {
    try {
      // In v11, we skip isHealthDataAvailable and go straight to authorization
      // which will fail gracefully if or when not available/supported.
      bool authorized = await _health.requestAuthorization(_types, permissions: _permissions);
      return authorized;
    } catch (e) {
      _logger.e('Error requesting health permissions: $e');
      return false;
    }
  }

  /// Pushes a SipHydro water log to the native health store
  Future<bool> pushWaterLog(WaterLog log) async {
    try {
      bool authorized = await requestPermissions();
      if (!authorized) return false;

      // writeHealthData returns bool
      bool success = await _health.writeHealthData(
        value: log.amountMl.toDouble(),
        type: HealthDataType.WATER,
        startTime: log.timestamp,
        endTime: log.timestamp,
        unit: HealthDataUnit.MILLILITER,
      );

      if (success) {
        _logger.i('Successfully pushed ${log.amountMl}ml to native health store');
      } else {
        _logger.w('Failed to push ${log.amountMl}ml to native health store');
      }
      return success;
    } catch (e) {
      _logger.e('Error pushing water log to health store: $e');
      return false;
    }
  }

  /// Fetches water logs from the native health store since a given timestamp
  Future<List<WaterLog>> fetchRecentWaterLogs(DateTime since) async {
    try {
      bool authorized = await requestPermissions();
      if (!authorized) return [];

      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        startTime: since,
        endTime: DateTime.now(),
        types: _types,
      );

      // Clean duplicates if any
      List<HealthDataPoint> cleaned = _health.removeDuplicates(healthData);

      List<WaterLog> logs = [];
      for (var point in cleaned) {
        double amount = 0;
        if (point.value is NumericHealthValue) {
          amount = (point.value as NumericHealthValue).numericValue.toDouble();
        }

        logs.add(WaterLog(
          id: 'health_${point.uuid}', 
          amountMl: amount.toInt(),
          timestamp: point.dateFrom,
          sourceType: 'native_health',
        ));
      }

      _logger.i('Fetched ${logs.length} water logs from native health store since $since');
      return logs;
    } catch (e) {
      _logger.e('Error fetching water logs from health store: $e');
      return [];
    }
  }
}

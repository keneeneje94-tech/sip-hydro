import 'package:health/health.dart';
import 'package:logger/logger.dart';
import 'health_integration_adapter.dart';

class ProductionHealthAdapter implements HealthIntegrationAdapter {
  final _logger = Logger();
  final Health _health = Health();
  
  final List<HealthDataType> _types = [HealthDataType.WATER];
  final List<HealthDataAccess> _permissions = [HealthDataAccess.READ_WRITE];

  @override
  Future<bool> requestPermissions() async {
    try {
      bool authorized = await _health.requestAuthorization(_types, permissions: _permissions);
      return authorized;
    } catch (e) {
      _logger.e('Health permissions error: $e');
      return false;
    }
  }

  @override
  Future<void> writeHydration(int amountMl, DateTime timestamp) async {
    try {
      final success = await requestPermissions();
      if (success) {
        await _health.writeHealthData(
          value: amountMl.toDouble(),
          type: HealthDataType.WATER,
          startTime: timestamp,
          endTime: timestamp,
          unit: HealthDataUnit.MILLILITER,
        );
        _logger.i('Wrote $amountMl ml to native health');
      }
    } catch (e) {
      _logger.e('Health write error: $e');
    }
  }

  @override
  Future<int> readTodayHydration() async {
    try {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      
      final success = await requestPermissions();
      if (success) {
        final data = await _health.getHealthDataFromTypes(
          startTime: midnight, 
          endTime: now, 
          types: _types
        );
        double total = 0;
        for (var point in data) {
          if (point.value is NumericHealthValue) {
            total += (point.value as NumericHealthValue).numericValue.toDouble();
          }
        }
        return total.toInt();
      }
    } catch (e) {
      _logger.e('Health read error: $e');
    }
    return 0;
  }
}

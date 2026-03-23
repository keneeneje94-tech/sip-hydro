import 'package:flutter_test/flutter_test.dart';
import 'package:sip_hydro/services/weather_service.dart';

void main() {
  group('WeatherService Target Adjustment', () {
    test('very_hot climate adds 750ml', () {
      expect(WeatherService.getTargetAdjustment('very_hot'), 750);
    });

    test('hot climate adds 500ml', () {
      expect(WeatherService.getTargetAdjustment('hot'), 500);
    });

    test('humid climate adds 500ml', () {
      expect(WeatherService.getTargetAdjustment('humid'), 500);
    });

    test('moderate climate adds 0ml', () {
      expect(WeatherService.getTargetAdjustment('moderate'), 0);
    });

    test('case insensitivity', () {
      expect(WeatherService.getTargetAdjustment('VERY_HOT'), 750);
    });
  });
}

import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../utils/retry_util.dart';

class WeatherService {
  // Production Note: For a real app, use --dart-define or a config file
  static const String _apiKey = String.fromEnvironment('OPEN_WEATHER_API_KEY', defaultValue: 'YOUR_OPENWEATHERMAP_API_KEY');

  static Future<String> getCurrentClimate() async {
    if (_apiKey == 'YOUR_OPENWEATHERMAP_API_KEY') {
      print('WeatherService: No API key provided. Defaulting to moderate.');
      return 'moderate';
    }

    try {
      // 1. Get current location with fallback
      Position? position;
      
      try {
        // High Accuracy Fetch (3s timeout)
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 3),
        );
      } catch (_) {
        print('WeatherService: High accuracy fetch failed, falling back to low.');
        // Low Accuracy Fetch (5s timeout)
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 5),
        );
      }

      if (position == null) return 'moderate';

      // 2. Fetch weather from OpenWeatherMap with Retry
      final url = 'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric';
      
      final response = await RetryUtil.retry(() async {
        final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
        if (res.statusCode != 200) throw Exception('Weather API Error: ${res.statusCode}');
        return res;
      }, maxAttempts: 2);

      final data = json.decode(response.body);
      final temp = (data['main']['temp'] as num).toDouble();
      final humidity = data['main']['humidity'] as int;

      if (temp > 30) return 'very_hot';
      if (temp > 25 || humidity > 70) return 'hot';
      return 'moderate';
    } catch (e) {
      print('WeatherService Resilience Error: $e');
    }
    return 'moderate';
  }

  static int getTargetAdjustment(String climate) {
    switch (climate.toLowerCase()) {
      case 'very_hot':
        return 750;
      case 'hot':
      case 'humid':
        return 500;
      default:
        return 0;
    }
  }
}

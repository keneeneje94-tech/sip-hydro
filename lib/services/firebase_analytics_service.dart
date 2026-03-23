import 'package:firebase_analytics/firebase_analytics.dart';
import 'analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  void logEvent(String name, {Map<String, dynamic>? parameters}) {
    // Firebase Analytics logEvent parameters are Map<String, Object>?
    _analytics.logEvent(
      name: name, 
      parameters: parameters?.map((k, v) => MapEntry(k, v as Object)),
    );
  }

  // Helper for screen tracking which is critical for beta
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }
}

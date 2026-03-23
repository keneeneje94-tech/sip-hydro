import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsAdapter {
  static Future<void> initialize() async {
    if (kDebugMode) {
      // Force disable Crashlytics in debug mode to avoid noise
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } else {
      // Handle Flutter errors automatically
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
      
      // Handle platform errors
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
  }

  static void log(String message) {
    FirebaseCrashlytics.instance.log(message);
  }

  static Future<void> recordError(dynamic error, StackTrace? stack, {bool fatal = false}) async {
    await FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }
}

import 'dart:async';
import 'dart:math';

class RetryUtil {
  static Future<T> retry<T>(
    Future<T> Function() action, {
    int maxAttempts = 3,
    Duration initialDelay = const Duration(milliseconds: 500),
    double backoffFactor = 2.0,
    bool Function(Object)? retryIf,
  }) async {
    int attempt = 0;
    Object? lastError;

    while (attempt < maxAttempts) {
      try {
        return await action();
      } catch (e) {
        lastError = e;
        attempt++;
        if (attempt >= maxAttempts || (retryIf != null && !retryIf(e))) {
          rethrow;
        }

        final delay = initialDelay * pow(backoffFactor, attempt - 1);
        await Future.delayed(delay);
      }
    }
    throw lastError!;
  }
}

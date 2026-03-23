import '../models/water_log.dart';

class PatternService {
  static String? analyzeGaps(List<WaterLog> logs, int wakeHour, int sleepHour) {
    if (logs.isEmpty) return null;

    final now = DateTime.now();
    final todayLogs = logs.where((l) => 
      l.timestamp.year == now.year && 
      l.timestamp.month == now.month && 
      l.timestamp.day == now.day
    ).toList();

    final morningLogs = todayLogs.where((l) => l.timestamp.hour < (wakeHour + 3)).toList();
    if (morningLogs.isEmpty && now.hour > (wakeHour + 4)) {
      return 'You missed your morning hydration. Shall we shift your early reminders?';
    }

    return null;
  }
}

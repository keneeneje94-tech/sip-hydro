abstract class AdaptiveHabitService {
  Future<int?> suggestTargetAdjustment(double currentWeight, String climate);
  Future<List<String>?> suggestReminderWindowShifts(List<DateTime> completionHistory);
}

class SipHydroAdaptiveService implements AdaptiveHabitService {
  @override
  Future<int?> suggestTargetAdjustment(double currentWeight, String climate) async {
    // Logic: If weather is detected as 'hot' via a service (to be added), 
    // suggest +250 or +500ml.
    if (climate == 'hot') {
      return 500;
    }
    return null;
  }

  @override
  Future<List<String>?> suggestReminderWindowShifts(List<DateTime> completionHistory) async {
    // Logic: Analyze history to see when user consistently misses logs.
    // If they miss morning logs, suggest shifting reminders earlier.
    return null;
  }
}

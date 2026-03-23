class RewardEngine {
  static List<String> checkMilestones(int currentStreak, int totalConsumed) {
    final achievements = <String>[];
    
    if (currentStreak == 3) achievements.add('3-Day Streaker');
    if (currentStreak == 7) achievements.add('Weekly Warrior');
    if (totalConsumed >= 10000) achievements.add('10L Milestone');
    
    return achievements;
  }
  
  static String? getThemeForMilestone(String achievement) {
    switch (achievement) {
      case 'Weekly Warrior': return 'Deep Ocean';
      case '10L Milestone': return 'Golden Sip';
      default: return null;
    }
  }
}

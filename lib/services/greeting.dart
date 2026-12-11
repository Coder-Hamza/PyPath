/// Home screen greeting helpers (pure functions, easy to test).
class Greeting {
  Greeting._();

  /// "Good morning" (5:00–11:59), "Good afternoon" (12:00–16:59),
  /// otherwise "Good evening".
  static String partOfDay(DateTime now) {
    final h = now.hour;
    if (h >= 5 && h < 12) return 'Good morning';
    if (h >= 12 && h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// e.g. "Good morning, Ayesha! 👋"
  static String greet(DateTime now, String name) =>
      '${partOfDay(now)}, $name! 👋';

  /// Motivation based on the current streak.
  static String streakMessage(int streak) {
    if (streak >= 30) return 'Unstoppable! 🏆';
    if (streak >= 7) return "You're on fire! 🔥🔥";
    if (streak >= 1) return 'Keep it up! 🔥';
    return 'Start your journey today! 🚀';
  }

  /// "Today: 15/30 min studied"
  static String todayLine(int minutesToday, int goalMinutes) =>
      'Today: $minutesToday/$goalMinutes min studied';
}

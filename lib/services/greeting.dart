import 'package:flutter/material.dart';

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

  /// e.g. "Good morning, Ayesha!" (the UI adds a waving-hand icon).
  static String greet(DateTime now, String name) => '${partOfDay(now)}, $name!';

  /// Motivation based on the current streak.
  static String streakMessage(int streak) {
    if (streak >= 30) return 'Unstoppable!';
    if (streak >= 7) return "You're on fire!";
    if (streak >= 1) return 'Keep it up!';
    return 'Start your journey today!';
  }

  /// Icon shown next to [streakMessage].
  static IconData streakIcon(int streak) {
    if (streak >= 30) return Icons.emoji_events_rounded;
    if (streak >= 1) return Icons.local_fire_department_rounded;
    return Icons.rocket_launch_rounded;
  }

  /// Colour of [streakIcon].
  static Color streakColor(int streak) {
    if (streak >= 30) return const Color(0xFFFFC857);
    if (streak >= 1) return const Color(0xFFFF7A1A);
    return const Color(0xFF00D4FF);
  }

  /// "Today: 15/30 min studied"
  static String todayLine(int minutesToday, int goalMinutes) =>
      'Today: $minutesToday/$goalMinutes min studied';
}

import 'package:flutter/material.dart';

/// Gamification levels, from 🐣 Hatchling (0 XP) to 🚀 AI Engineer (5001+).
enum XpLevel {
  hatchling('Hatchling', '🐣', 0),
  snakeCharmer('Snake Charmer', '🐍', 101),
  codeApprentice('Code Apprentice', '💻', 301),
  pythonWarrior('Python Warrior', '⚡', 601),
  aiExplorer('AI Explorer', '🤖', 1001),
  mlNinja('ML Ninja', '🧠', 2001),
  aiEngineer('AI Engineer', '🚀', 5001);

  final String title;
  final String emoji;

  /// First XP value of this level.
  final int minXp;
  const XpLevel(this.title, this.emoji, this.minXp);

  /// Plain-text label for shares (UI shows [icon] + [title] instead).
  String get label => '$emoji $title';

  /// Badge icon shown in the UI.
  IconData get icon => switch (this) {
    XpLevel.hatchling => Icons.egg_rounded,
    XpLevel.snakeCharmer => Icons.gesture_rounded,
    XpLevel.codeApprentice => Icons.terminal_rounded,
    XpLevel.pythonWarrior => Icons.bolt_rounded,
    XpLevel.aiExplorer => Icons.explore_rounded,
    XpLevel.mlNinja => Icons.psychology_rounded,
    XpLevel.aiEngineer => Icons.rocket_launch_rounded,
  };

  /// Badge colour, warming up as the learner levels up.
  Color get color => switch (this) {
    XpLevel.hatchling => const Color(0xFF7FDBFF),
    XpLevel.snakeCharmer => const Color(0xFF00E676),
    XpLevel.codeApprentice => const Color(0xFF00D4FF),
    XpLevel.pythonWarrior => const Color(0xFFFFC857),
    XpLevel.aiExplorer => const Color(0xFF7C4DFF),
    XpLevel.mlNinja => const Color(0xFFFF6FB5),
    XpLevel.aiEngineer => const Color(0xFFFF7A1A),
  };

  /// Level 1–7.
  int get number => index + 1;

  XpLevel? get next => index + 1 < values.length ? values[index + 1] : null;

  bool get isMax => next == null;

  static XpLevel forXp(int xp) {
    var level = hatchling;
    for (final l in values) {
      if (xp >= l.minXp) level = l;
    }
    return level;
  }

  /// 0.0–1.0 progress through this level towards the next one.
  double progressFor(int xp) {
    final n = next;
    if (n == null) return 1;
    return ((xp - minXp) / (n.minXp - minXp)).clamp(0.0, 1.0);
  }

  /// XP still needed for the next level (0 at the max level).
  int xpToNext(int xp) =>
      next == null ? 0 : (next!.minXp - xp).clamp(0, 1 << 30);
}

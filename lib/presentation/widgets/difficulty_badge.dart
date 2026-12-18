import 'package:flutter/material.dart';

import '../../domain/models/difficulty.dart';

/// Signal-bars icon + Beginner / Intermediate / Advanced pill.
class DifficultyBadge extends StatelessWidget {
  final Difficulty difficulty;

  /// Compact = smaller text (topic lists).
  final bool compact;

  const DifficultyBadge({
    super.key,
    required this.difficulty,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = difficulty.color;
    final style =
        (compact
                ? Theme.of(context).textTheme.labelSmall
                : Theme.of(context).textTheme.labelMedium)
            ?.copyWith(color: color, fontWeight: FontWeight.w700);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(difficulty.icon, size: compact ? 11 : 14, color: color),
          SizedBox(width: compact ? 3 : 4),
          Text(
            difficulty.label,
            style: compact ? style?.copyWith(fontSize: 10.5) : style,
          ),
        ],
      ),
    );
  }
}

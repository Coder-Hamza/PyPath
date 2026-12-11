import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Rounded gradient progress bar that animates whenever [value] changes.
class GradientProgressBar extends StatelessWidget {
  /// Progress from 0.0 to 1.0.
  final double value;
  final double height;
  final Gradient gradient;

  /// Track colour (defaults to the theme's card border).
  final Color? backgroundColor;
  final Duration duration;

  const GradientProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.gradient = AppTheme.primaryGradient,
    this.backgroundColor,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: backgroundColor ?? AppTheme.cardBorder,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: clamped),
          duration: duration,
          curve: Curves.easeOutCubic,
          builder: (context, animated, _) {
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: animated,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

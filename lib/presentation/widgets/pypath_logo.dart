import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The PyPath logo: the app icon (snake + lightning bolt) with a soft glow.
class PyPathLogo extends StatelessWidget {
  static const String asset = 'assets/icon/app_icon.png';

  final double size;

  /// 0..1 extra glow (the splash pulses this).
  final double glow;

  const PyPathLogo({super.key, this.size = 48, this.glow = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.25 + 0.35 * glow),
            blurRadius: size * (0.3 + 0.5 * glow),
            spreadRadius: size * 0.04 * glow,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          // Fallback if the asset is missing for any reason.
          errorBuilder: (_, _, _) => Container(
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: Icon(
              Icons.bolt_rounded,
              color: Colors.white,
              size: size * 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

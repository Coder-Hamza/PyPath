import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// One look for every icon in the app: Material rounded glyphs in the
/// brand colours. Use these instead of emoji, which render differently
/// (or as boxes) on every platform and break the dark UI.
class AppGlyph {
  final IconData icon;
  final Color color;
  const AppGlyph(this.icon, this.color);

  // Gamification
  static const streak = AppGlyph(Icons.local_fire_department_rounded, _fire);
  static const trophy = AppGlyph(Icons.emoji_events_rounded, _gold);
  static const certificate = AppGlyph(
    Icons.workspace_premium_rounded,
    _gold,
  );
  static const xp = AppGlyph(Icons.auto_awesome_rounded, _gold);
  static const freeze = AppGlyph(Icons.ac_unit_rounded, _ice);
  static const freezeUsed = AppGlyph(Icons.severe_cold_rounded, _iceDim);
  static const challenge = AppGlyph(Icons.bolt_rounded, AppColors.warning);
  static const celebrate = AppGlyph(Icons.celebration_rounded, _pink);
  static const sparkle = AppGlyph(Icons.auto_awesome_rounded, _mint);
  static const target = AppGlyph(Icons.track_changes_rounded, _pink);
  static const finish = AppGlyph(Icons.sports_score_rounded, AppColors.accent);
  static const rocket = AppGlyph(Icons.rocket_launch_rounded, AppColors.accent);
  static const strong = AppGlyph(
    Icons.fitness_center_rounded,
    AppColors.warning,
  );

  // Learning
  static const lesson = AppGlyph(Icons.menu_book_rounded, AppColors.accent);
  static const revision = AppGlyph(Icons.auto_stories_rounded, _violet);
  static const brain = AppGlyph(Icons.psychology_rounded, _violet);
  static const unlock = AppGlyph(Icons.lock_open_rounded, AppColors.success);
  static const lock = AppGlyph(Icons.lock_rounded, AppColors.textMuted);
  static const pin = AppGlyph(Icons.push_pin_rounded, _pink);
  static const notes = AppGlyph(Icons.edit_note_rounded, AppColors.warning);
  static const card = AppGlyph(Icons.badge_rounded, _violet);
  static const flag = AppGlyph(Icons.flag_rounded, AppColors.error);
  static const tip = AppGlyph(Icons.lightbulb_rounded, AppColors.warning);
  static const timer = AppGlyph(Icons.timer_rounded, AppColors.textSecondary);
  static const alarm = AppGlyph(Icons.alarm_rounded, AppColors.accent);
  static const location = AppGlyph(Icons.place_rounded, AppColors.accent);
  static const done = AppGlyph(Icons.check_circle_rounded, AppColors.success);
  static const wrong = AppGlyph(Icons.cancel_rounded, AppColors.error);
  static const thinking = AppGlyph(Icons.help_rounded, AppColors.warning);
  static const repeat = AppGlyph(Icons.autorenew_rounded, _violet);
  static const up = AppGlyph(Icons.trending_up_rounded, AppColors.success);
  static const down = AppGlyph(Icons.trending_down_rounded, AppColors.error);
  static const same = AppGlyph(
    Icons.trending_flat_rounded,
    AppColors.textSecondary,
  );
  static const wave = AppGlyph(Icons.waving_hand_rounded, _gold);
  static const python = AppGlyph(Icons.code_rounded, AppColors.pythonYellow);
  static const robot = AppGlyph(Icons.smart_toy_rounded, AppColors.accent);
  static const heart = AppGlyph(Icons.favorite_rounded, AppColors.error);
  static const bug = AppGlyph(Icons.bug_report_rounded, AppColors.error);
  static const eye = AppGlyph(Icons.visibility_rounded, AppColors.accent);
  static const chat = AppGlyph(Icons.forum_rounded, _violet);
  static const crash = AppGlyph(Icons.error_rounded, AppColors.error);

  static const Color _fire = Color(0xFFFF7A1A);
  static const Color _gold = Color(0xFFFFC857);
  static const Color _ice = Color(0xFF7FDBFF);
  static const Color _iceDim = Color(0xFF5E7A99);
  static const Color _pink = Color(0xFFFF6FB5);
  static const Color _mint = Color(0xFF64FFDA);
  static const Color _violet = Color(0xFFB388FF);
}

/// A glowing gradient tile with a white glyph: the app's replacement for
/// large decorative emoji (level badges, challenge types, empty states).
class GlyphBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  /// Circle instead of a rounded square.
  final bool circle;

  const GlyphBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.circle = false,
  });

  GlyphBadge.of(
    AppGlyph glyph, {
    super.key,
    this.size = 44,
    this.circle = false,
  }) : icon = glyph.icon,
       color = glyph.color;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final darker = hsl
        .withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0))
        .withSaturation((hsl.saturation + 0.1).clamp(0.0, 1.0))
        .toColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, darker],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.55, color: Colors.white),
    );
  }
}

/// An icon followed by text on one line (replaces "🔥 3 days" strings).
class IconText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  final Color? iconColor;
  final TextStyle? style;
  final double? iconSize;
  final MainAxisSize mainAxisSize;
  final TextAlign? textAlign;

  const IconText(
    this.icon,
    this.text, {
    super.key,
    this.color,
    this.iconColor,
    this.style,
    this.iconSize,
    this.mainAxisSize = MainAxisSize.min,
    this.textAlign,
  });

  IconText.of(
    AppGlyph glyph,
    this.text, {
    super.key,
    this.color,
    this.style,
    this.iconSize,
    this.mainAxisSize = MainAxisSize.min,
    this.textAlign,
  }) : icon = glyph.icon,
       iconColor = glyph.color;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? DefaultTextStyle.of(context).style).copyWith(
      color: color ?? style?.color,
    );
    final size = iconSize ?? (base.fontSize ?? 14) * 1.15;
    return Row(
      mainAxisSize: mainAxisSize,
      children: [
        Icon(icon, size: size, color: iconColor ?? color ?? base.color),
        SizedBox(width: size * 0.35),
        Flexible(
          child: Text(text, style: base, textAlign: textAlign),
        ),
      ],
    );
  }
}

/// Inline icon for [Text.rich] / [TextSpan] (keeps wrapping and baseline).
WidgetSpan iconSpan(IconData icon, {Color? color, double size = 16}) =>
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Icon(icon, size: size, color: color),
      ),
    );

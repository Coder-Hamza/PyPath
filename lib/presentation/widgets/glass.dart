import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The PyPath screen background: the theme's two-tone gradient, a faint
/// terminal dot grid (fading out towards the bottom) and three soft light
/// orbs. Every screen sits on it, so cards made of translucent "glass"
/// ([AppTheme.card]) pick up the light behind them.
///
/// The orbs are radial gradients, not real blurs: they look like a heavily
/// blurred circle but cost almost nothing, and nothing here animates, so an
/// idle screen never repaints.
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.palette;
    return DecoratedBox(
      key: const ValueKey('glass-background'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.background, p.backgroundBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _BackdropPainter(
                grid: p.grid,
                orbA: p.orbA,
                orbB: p.orbB,
                orbC: p.orbC,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final Color grid;
  final Color orbA;
  final Color orbB;
  final Color orbC;

  const _BackdropPainter({
    required this.grid,
    required this.orbA,
    required this.orbB,
    required this.orbC,
  });

  static const double spacing = 22;

  void _orb(Canvas canvas, Offset c, double r, Color color, double alpha) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(rect),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // Light first, so the dot grid sits on top of it.
    _orb(canvas, Offset(w * 0.95, h * 0.06), w * 0.75, orbA, 0.42);
    _orb(canvas, Offset(w * 0.02, h * 0.92), w * 0.85, orbB, 0.26);
    _orb(canvas, Offset(w * 0.45, h * 0.45), w * 0.6, orbC, 0.08);

    // Terminal dot grid, strongest at the top, gone by 70% of the height.
    final fadeEnd = h * 0.7;
    final dot = Paint();
    for (double y = spacing / 2; y < fadeEnd; y += spacing) {
      final a = (1 - y / fadeEnd).clamp(0.0, 1.0);
      dot.color = grid.withValues(alpha: grid.a * a);
      for (double x = spacing / 2; x < w; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.9, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) =>
      old.grid != grid ||
      old.orbA != orbA ||
      old.orbB != orbB ||
      old.orbC != orbC;
}

/// Frosted-glass panel: translucent fill with a top-left sheen, a hairline
/// edge that catches the light, and a soft (optionally coloured) glow.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;

  /// Tints the glass, e.g. green for a finished phase.
  final Color? tint;

  /// Coloured edge instead of the neutral highlight.
  final Color? borderColor;

  /// Coloured outer glow.
  final Color? glow;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.radius = 22,
    this.tint,
    this.borderColor,
    this.glow,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: [
            BoxShadow(
              color: (glow ?? Colors.black).withValues(
                alpha: glow == null ? 0.25 : 0.22,
              ),
              blurRadius: glow == null ? 18 : 26,
              offset: glow == null ? const Offset(0, 8) : Offset.zero,
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: r,
            child: Ink(
              decoration: AppTheme.glassDecoration(
                radius: radius,
                tint: tint,
                borderColor: borderColor,
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text painted with the brand gradient (cyan → violet), for hero titles.
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;
  final TextAlign? textAlign;
  final int? maxLines;

  const GradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = AppTheme.primaryGradient,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (bounds) =>
        gradient.createShader(Offset.zero & bounds.size),
    child: Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    ),
  );
}

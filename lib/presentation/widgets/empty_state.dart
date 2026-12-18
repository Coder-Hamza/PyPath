import 'dart:math' as math;

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Which hand-drawn illustration to show.
enum EmptyArt { bookmarks, search, notes, chat, offline, error }

/// Friendly empty / error state: a painted illustration, title, message and
/// an optional action button.
class EmptyState extends StatelessWidget {
  final EmptyArt art;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.art,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZoomIn(
              duration: const Duration(milliseconds: 500),
              child: EmptyIllustration(art: art, size: 150),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.arrow_forward_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The illustration on its own (a gently floating painting).
class EmptyIllustration extends StatefulWidget {
  final EmptyArt art;
  final double size;
  const EmptyIllustration({super.key, required this.art, this.size = 150});

  @override
  State<EmptyIllustration> createState() => _EmptyIllustrationState();
}

class _EmptyIllustrationState extends State<EmptyIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A fixed square, centred: in a ListView the painter would otherwise be
    // stretched to the full width and draw over the text below it.
    return Center(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _float,
          builder: (context, _) => CustomPaint(
            painter: _EmptyPainter(
              art: widget.art,
              t: Curves.easeInOut.transform(_float.value),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPainter extends CustomPainter {
  final EmptyArt art;
  final double t; // 0..1 float animation

  _EmptyPainter({required this.art, required this.t});

  Color get _color => switch (art) {
    EmptyArt.bookmarks => AppTheme.secondary,
    EmptyArt.search => AppTheme.accent,
    EmptyArt.notes => AppTheme.warning,
    EmptyArt.chat => AppTheme.accent,
    EmptyArt.offline => AppTheme.textSecondary,
    EmptyArt.error => AppTheme.error,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final color = _color;

    // Soft backdrop blob + ground shadow.
    canvas.drawCircle(
      c,
      s * 0.46,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: c, radius: s * 0.46)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, s * 0.86),
        width: s * (0.46 - 0.06 * t),
        height: s * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // Sparkles.
    final sparkle = Paint()..color = color.withValues(alpha: 0.7);
    for (final (dx, dy, r) in [
      (0.16, 0.22, 3.0),
      (0.84, 0.3, 2.2),
      (0.8, 0.72, 2.6),
    ]) {
      canvas.drawCircle(
        Offset(s * dx, s * dy + math.sin(t * math.pi * 2 + dx * 9) * 3),
        r * (0.8 + 0.4 * t),
        sparkle,
      );
    }

    canvas.save();
    canvas.translate(0, -6 * t); // float
    switch (art) {
      case EmptyArt.bookmarks:
        _bookmark(canvas, s, color);
      case EmptyArt.search:
        _magnifier(canvas, s, color);
      case EmptyArt.notes:
        _notepad(canvas, s, color);
      case EmptyArt.chat:
        _bubbles(canvas, s, color);
      case EmptyArt.offline:
        _cloud(canvas, s, color);
      case EmptyArt.error:
        _warning(canvas, s, color);
    }
    canvas.restore();
  }

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _card(Canvas canvas, Rect r, Color border) {
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(14));
    canvas.drawRRect(rr, _fill(AppTheme.card));
    canvas.drawRRect(rr, _stroke(border.withValues(alpha: 0.6), 2));
  }

  void _lines(Canvas canvas, Rect r, int count, Color color) {
    for (var i = 0; i < count; i++) {
      final y = r.top + r.height * (0.25 + i * 0.17);
      final w = r.width * (i.isEven ? 0.62 : 0.45);
      canvas.drawLine(
        Offset(r.left + r.width * 0.18, y),
        Offset(r.left + r.width * 0.18 + w, y),
        _stroke(color.withValues(alpha: 0.35), 4),
      );
    }
  }

  void _bookmark(Canvas canvas, double s, Color color) {
    final r = Rect.fromLTWH(s * 0.28, s * 0.2, s * 0.44, s * 0.56);
    _card(canvas, r, color);
    _lines(canvas, r, 4, AppTheme.textSecondary);
    final ribbon = Path()
      ..moveTo(s * 0.56, s * 0.16)
      ..lineTo(s * 0.68, s * 0.16)
      ..lineTo(s * 0.68, s * 0.42)
      ..lineTo(s * 0.62, s * 0.37)
      ..lineTo(s * 0.56, s * 0.42)
      ..close();
    canvas.drawPath(ribbon, _fill(color));
  }

  void _magnifier(Canvas canvas, double s, Color color) {
    final r = Rect.fromLTWH(s * 0.22, s * 0.24, s * 0.4, s * 0.5);
    _card(canvas, r, AppTheme.cardBorder);
    _lines(canvas, r, 4, AppTheme.textSecondary);
    final lens = Offset(s * 0.6, s * 0.5);
    canvas.drawCircle(
      lens,
      s * 0.13,
      _fill(AppTheme.background.withValues(alpha: 0.6)),
    );
    canvas.drawCircle(lens, s * 0.13, _stroke(color, 6));
    canvas.drawLine(
      lens + Offset(s * 0.095, s * 0.095),
      lens + Offset(s * 0.2, s * 0.2),
      _stroke(color, 9),
    );
    // Question mark inside the lens.
    final tp = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: color,
          fontSize: s * 0.14,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, lens - Offset(tp.width / 2, tp.height / 2));
  }

  void _notepad(Canvas canvas, double s, Color color) {
    final r = Rect.fromLTWH(s * 0.27, s * 0.18, s * 0.46, s * 0.6);
    _card(canvas, r, color);
    // Spiral rings.
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(r.left + r.width * (0.2 + i * 0.2), r.top),
        5,
        _stroke(AppTheme.textSecondary, 2.5),
      );
    }
    _lines(canvas, r, 4, AppTheme.textSecondary);
    // Pencil.
    canvas.save();
    canvas.translate(s * 0.7, s * 0.6);
    canvas.rotate(-math.pi / 4);
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(-s * 0.05, -s * 0.28, s * 0.1, s * 0.26),
      const Radius.circular(3),
    );
    canvas.drawRRect(body, _fill(color));
    final tip = Path()
      ..moveTo(-s * 0.05, -s * 0.02)
      ..lineTo(s * 0.05, -s * 0.02)
      ..lineTo(0, s * 0.06)
      ..close();
    canvas.drawPath(tip, _fill(AppColors.artSkin));
    canvas.restore();
  }

  void _bubbles(Canvas canvas, double s, Color color) {
    final left = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.16, s * 0.24, s * 0.46, s * 0.26),
      const Radius.circular(18),
    );
    canvas.drawRRect(left, _fill(AppTheme.card));
    canvas.drawRRect(
      left,
      _stroke(AppTheme.secondary.withValues(alpha: 0.7), 2),
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(s * (0.28 + i * 0.11), s * 0.37),
        s * 0.028,
        _fill(AppTheme.secondary.withValues(alpha: 0.4 + 0.2 * i)),
      );
    }
    final right = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.4, s * 0.52, s * 0.44, s * 0.22),
      const Radius.circular(18),
    );
    canvas.drawRRect(right, _fill(color.withValues(alpha: 0.25)));
    canvas.drawRRect(right, _stroke(color, 2));
    canvas.drawLine(
      Offset(s * 0.48, s * 0.6),
      Offset(s * 0.74, s * 0.6),
      _stroke(color.withValues(alpha: 0.7), 4),
    );
    canvas.drawLine(
      Offset(s * 0.48, s * 0.67),
      Offset(s * 0.66, s * 0.67),
      _stroke(color.withValues(alpha: 0.5), 4),
    );
  }

  void _cloud(Canvas canvas, double s, Color color) {
    final p = Paint()..color = AppTheme.card;
    final border = _stroke(color, 2.5);
    final path = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(s * 0.38, s * 0.52), radius: s * 0.14),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(s * 0.54, s * 0.42), radius: s * 0.18),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(s * 0.68, s * 0.54), radius: s * 0.12),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.26, s * 0.5, s * 0.52, s * 0.16),
          Radius.circular(s * 0.08),
        ),
      );
    canvas.drawPath(path, p);
    canvas.drawPath(path, border);
    // Slash = no connection.
    canvas.drawLine(
      Offset(s * 0.3, s * 0.3),
      Offset(s * 0.72, s * 0.74),
      _stroke(AppTheme.error, 7),
    );
  }

  void _warning(Canvas canvas, double s, Color color) {
    final tri = Path()
      ..moveTo(s * 0.5, s * 0.2)
      ..lineTo(s * 0.8, s * 0.72)
      ..lineTo(s * 0.2, s * 0.72)
      ..close();
    canvas.drawPath(tri, _fill(AppTheme.card));
    canvas.drawPath(tri, _stroke(color, 5));
    canvas.drawLine(
      Offset(s * 0.5, s * 0.38),
      Offset(s * 0.5, s * 0.56),
      _stroke(color, 8),
    );
    canvas.drawCircle(Offset(s * 0.5, s * 0.64), 5, _fill(color));
  }

  @override
  bool shouldRepaint(_EmptyPainter old) => old.t != t || old.art != art;
}

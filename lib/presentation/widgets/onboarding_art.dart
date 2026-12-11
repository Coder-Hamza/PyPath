import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Twinkling, slowly drifting star field (background animation).
class StarField extends StatefulWidget {
  final int stars;
  const StarField({super.key, this.stars = 70});

  @override
  State<StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<StarField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  )..repeat();
  late final List<_Star> _stars = () {
    final rnd = math.Random(42);
    return List.generate(
      widget.stars,
      (_) => _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        r: 0.6 + rnd.nextDouble() * 1.6,
        speed: 0.2 + rnd.nextDouble() * 0.8,
        phase: rnd.nextDouble() * math.pi * 2,
        tint: rnd.nextInt(5),
      ),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _StarPainter(_stars, _c),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Star {
  final double x, y, r, speed, phase;
  final int tint;
  const _Star({
    required this.x,
    required this.y,
    required this.r,
    required this.speed,
    required this.phase,
    required this.tint,
  });
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final Animation<double> t;
  _StarPainter(this.stars, this.t) : super(repaint: t);

  static const _tints = [
    Colors.white,
    Colors.white,
    Colors.white,
    AppTheme.accent,
    AppTheme.secondary,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final time = t.value * math.pi * 2;
    final paint = Paint();
    for (final s in stars) {
      // Drift slowly upwards and wrap around.
      final y = (s.y - t.value * s.speed * 0.3) % 1.0;
      final twinkle =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin(time * 6 * s.speed + s.phase));
      paint.color = _tints[s.tint].withValues(alpha: twinkle * 0.8);
      canvas.drawCircle(Offset(s.x * size.width, y * size.height), s.r, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}

/// Animated logo: a gradient Python badge with a snake slithering around it.
class SnakeLogo extends StatefulWidget {
  final double size;
  const SnakeLogo({super.key, this.size = 200});

  @override
  State<SnakeLogo> createState() => _SnakeLogoState();
}

class _SnakeLogoState extends State<SnakeLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final glow = 0.5 + 0.5 * math.sin(_c.value * math.pi * 4);
          return Stack(
            alignment: Alignment.center,
            children: [
              // Soft pulsing glow.
              Container(
                width: s * 0.56,
                height: s * 0.56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accent.withValues(
                        alpha: 0.25 + glow * 0.3,
                      ),
                      blurRadius: 30 + glow * 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              // Badge with the classic two-snake Python colours.
              Container(
                width: s * 0.5,
                height: s * 0.5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.pythonBlue,
                      AppColors.pythonBlueDark,
                      AppColors.pythonYellow,
                    ],
                    stops: [0, 0.55, 1],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Py',
                  style: TextStyle(
                    fontSize: s * 0.17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
              ),
              CustomPaint(size: Size(s, s), painter: _SnakePainter(_c.value)),
            ],
          );
        },
      ),
    );
  }
}

class _SnakePainter extends CustomPainter {
  final double t;
  _SnakePainter(this.t);

  static const int _segments = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.width * 0.38;
    final headAngle = t * math.pi * 2;
    Offset at(int i) {
      final a = headAngle - i * 0.105;
      final wobble = math.sin(i * 0.7 - t * math.pi * 12) * size.width * 0.025;
      return c + Offset(math.cos(a), math.sin(a)) * (radius + wobble);
    }

    final paint = Paint()..style = PaintingStyle.fill;
    // Body: tail first so the head is drawn on top.
    for (var i = _segments - 1; i >= 0; i--) {
      final f = 1 - i / _segments;
      final r = size.width * (0.012 + 0.03 * f);
      paint.color = Color.lerp(AppColors.pythonYellow, AppColors.success, f)!;
      canvas.drawCircle(at(i), r, paint);
    }
    // Eyes.
    final head = at(0);
    final dir = head - at(1);
    final n = dir.distance == 0 ? const Offset(1, 0) : dir / dir.distance;
    final perp = Offset(-n.dy, n.dx);
    final eye = size.width * 0.012;
    paint.color = Colors.black;
    canvas.drawCircle(head + perp * eye * 1.6 + n * eye, eye, paint);
    canvas.drawCircle(head - perp * eye * 1.6 + n * eye, eye, paint);
  }

  @override
  bool shouldRepaint(_SnakePainter old) => old.t != t;
}

/// Types phrases one after another with pauses and a blinking cursor:
/// "Learn Python." … "Build AI." … "Get Hired."
class TypewriterText extends StatefulWidget {
  final List<String> phrases;
  final TextStyle? style;
  final Duration charDelay;
  final Duration pause;

  const TypewriterText({
    super.key,
    required this.phrases,
    this.style,
    this.charDelay = const Duration(milliseconds: 70),
    this.pause = const Duration(milliseconds: 650),
  });

  /// Text visible after [elapsed] (pure, for tests).
  static String visibleAt(
    List<String> phrases,
    Duration elapsed, {
    Duration charDelay = const Duration(milliseconds: 70),
    Duration pause = const Duration(milliseconds: 650),
  }) {
    var ms = elapsed.inMilliseconds;
    final shown = <String>[];
    for (final p in phrases) {
      final typing = p.length * charDelay.inMilliseconds;
      if (ms < typing) {
        shown.add(p.substring(0, ms ~/ charDelay.inMilliseconds));
        return shown.join(' ');
      }
      shown.add(p);
      ms -= typing + pause.inMilliseconds;
      if (ms < 0) return shown.join(' ');
    }
    return shown.join(' ');
  }

  static Duration totalDuration(
    List<String> phrases,
    Duration charDelay,
    Duration pause,
  ) => Duration(
    milliseconds: phrases.fold<int>(
      0,
      (s, p) => s + p.length * charDelay.inMilliseconds + pause.inMilliseconds,
    ),
  );

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText>
    with TickerProviderStateMixin {
  late final Duration _total = TypewriterText.totalDuration(
    widget.phrases,
    widget.charDelay,
    widget.pause,
  );
  late final AnimationController _typing = AnimationController(
    vsync: this,
    duration: _total,
  )..forward();
  late final AnimationController _cursor = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 530),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _typing.dispose();
    _cursor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.phrases.join(' ');
    return Semantics(
      label: full,
      child: AnimatedBuilder(
        animation: Listenable.merge([_typing, _cursor]),
        builder: (_, _) {
          final text = TypewriterText.visibleAt(
            widget.phrases,
            _total * _typing.value,
            charDelay: widget.charDelay,
            pause: widget.pause,
          );
          return Stack(
            alignment: Alignment.center,
            children: [
              // Invisible full text reserves the final size (no jumping).
              Opacity(
                opacity: 0,
                child: Text(
                  '$full |',
                  textAlign: TextAlign.center,
                  style: widget.style,
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: text),
                    TextSpan(
                      text: '|',
                      style: TextStyle(
                        color: AppTheme.accent.withValues(alpha: _cursor.value),
                      ),
                    ),
                  ],
                ),
                key: const ValueKey('typewriter'),
                textAlign: TextAlign.center,
                style: widget.style,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Button with an animated glowing shadow ("Start Your Journey").
class GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  const GlowButton({super.key, required this.label, this.onPressed});

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.accent.withValues(alpha: 0.25 + 0.35 * _c.value),
              blurRadius: 14 + 18 * _c.value,
              spreadRadius: 1 + 2 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
      child: ElevatedButton(
        onPressed: widget.onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
        ),
        child: Text(
          widget.label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

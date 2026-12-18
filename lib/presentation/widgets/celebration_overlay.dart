import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Shows a full-screen confetti celebration when a phase is completed.
Future<void> showPhaseCelebration(
  BuildContext context, {
  required int phaseId,
  required String phaseTitle,
  int? unlockedPhaseId,
  String? unlockedPhaseTitle,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Phase complete',
    barrierColor: Colors.black.withValues(alpha: 0.75),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, _, _) => _CelebrationView(
      phaseId: phaseId,
      phaseTitle: phaseTitle,
      unlockedPhaseId: unlockedPhaseId,
      unlockedPhaseTitle: unlockedPhaseTitle,
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.9, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: child,
      ),
    ),
  );
}

class _CelebrationView extends StatelessWidget {
  final int phaseId;
  final String phaseTitle;
  final int? unlockedPhaseId;
  final String? unlockedPhaseTitle;

  const _CelebrationView({
    required this.phaseId,
    required this.phaseTitle,
    this.unlockedPhaseId,
    this.unlockedPhaseTitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final finishedAll = unlockedPhaseId == null;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          const Positioned.fill(child: IgnorePointer(child: ConfettiBurst())),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppTheme.accent.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.25),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BounceInDown(
                      duration: const Duration(milliseconds: 900),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: Icon(
                          finishedAll
                              ? Icons.workspace_premium_rounded
                              : Icons.emoji_events_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: Text(
                        finishedAll
                            ? 'PyPath Complete!'
                            : 'Phase $phaseId Complete!',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeInUp(
                      delay: const Duration(milliseconds: 400),
                      child: Text(
                        'Shabash! You mastered "$phaseTitle".',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeInUp(
                      delay: const Duration(milliseconds: 550),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color:
                              (finishedAll
                                      ? AppTheme.warning
                                      : AppTheme.success)
                                  .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              finishedAll
                                  ? Icons.workspace_premium_rounded
                                  : Icons.lock_open_rounded,
                              color: finishedAll
                                  ? AppTheme.warning
                                  : AppTheme.success,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                finishedAll
                                    ? 'You completed all 10 phases. You are job ready!'
                                    : 'Unlocked Phase $unlockedPhaseId: $unlockedPhaseTitle',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Falling confetti, drawn with a CustomPainter (no extra packages).
class ConfettiBurst extends StatefulWidget {
  final int particleCount;
  final Duration duration;

  const ConfettiBurst({
    super.key,
    this.particleCount = 140,
    this.duration = const Duration(milliseconds: 4200),
  });

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  static const _colors = [
    AppTheme.accent,
    AppTheme.secondary,
    AppTheme.success,
    AppTheme.warning,
    AppColors.confettiPink,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    _particles = List.generate(widget.particleCount, (_) {
      return _Particle(
        x: rnd.nextDouble(),
        delay: rnd.nextDouble() * 0.35,
        speed: 0.7 + rnd.nextDouble() * 0.6,
        size: 5 + rnd.nextDouble() * 7,
        sway: 10 + rnd.nextDouble() * 30,
        swayFreq: 1 + rnd.nextDouble() * 3,
        spin: (rnd.nextDouble() - 0.5) * 12,
        color: _colors[rnd.nextInt(_colors.length)],
        isCircle: rnd.nextBool(),
      );
    });
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          CustomPaint(painter: _ConfettiPainter(_particles, _controller.value)),
    );
  }
}

class _Particle {
  final double x, delay, speed, size, sway, swayFreq, spin;
  final Color color;
  final bool isCircle;

  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.sway,
    required this.swayFreq,
    required this.spin,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  _ConfettiPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final y = -20 + local * p.speed * (size.height + 60);
      if (y > size.height + 20) continue;
      final x = p.x * size.width + sin(local * pi * 2 * p.swayFreq) * p.sway;
      // Fade out over the last 20% of the animation.
      final opacity = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      paint.color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * p.spin);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

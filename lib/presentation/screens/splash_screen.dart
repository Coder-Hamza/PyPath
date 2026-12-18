import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../services/backup_service.dart';
import '../../services/certificate_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/daily_challenge_service.dart';
import '../../services/glossary_service.dart';
import '../../services/notes_service.dart';
import '../../services/notification_service.dart';
import '../../services/progress_service.dart';
import '../../services/report_service.dart';
import '../../services/revision_service.dart';
import '../../services/snippet_service.dart';
import '../../services/user_prefs_service.dart';
import '../../services/xp_service.dart';
import '../widgets/pypath_logo.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import '../widgets/glass.dart';

export '../widgets/pypath_logo.dart' show PyPathLogo;

/// Animated splash. Loads saved data in the background (at least ~2.2 s of
/// animation), then opens onboarding (first run) or the home screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  /// One-shot intro: logo drop-in, ring sweep, title letters.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();

  /// Looping glow pulse.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final progress = context.read<ProgressService>();
    final prefs = context.read<UserPrefsService>();
    final notes = context.read<NotesService>();
    final reminders = context.read<NotificationService>();
    final glossary = context.read<GlossaryService>();
    final connectivity = context.read<ConnectivityService>();
    final backup = context.read<BackupService>();
    final challenges = context.read<DailyChallengeService>();
    final xp = context.read<XpService>();
    final revisions = context.read<RevisionService>();
    final certificates = context.read<CertificateService>();
    final snippets = context.read<SnippetService>();
    final reports = context.read<ReportService>();

    Future<void> safe(Future<void> Function() f) async {
      try {
        await f();
      } catch (e) {
        debugPrint('Startup step failed: $e');
      }
    }

    await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 2200)),
      safe(progress.init),
      safe(prefs.init),
      safe(notes.init),
      safe(reminders.init),
      safe(glossary.init),
      safe(connectivity.init),
      safe(snippets.init),
      safe(reports.init),
    ]);
    // These build on the loaded progress & settings.
    await Future.wait([
      safe(challenges.init),
      safe(revisions.init),
      safe(certificates.init),
    ]);
    await safe(xp.init);
    // Keep a local JSON backup up to date whenever saved data changes.
    backup.watch([
      progress,
      prefs,
      notes,
      glossary,
      snippets,
      challenges,
      revisions,
      certificates,
    ]);
    unawaited(backup.writeBackup());
    if (!mounted) return;

    final Widget next = prefs.onboardingDone
        ? const HomeScreen()
        : const OnboardingScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        settings: RouteSettings(
          name: prefs.onboardingDone
              ? HomeScreen.routeName
              : OnboardingScreen.routeName,
        ),
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => GlassBackground(child: next),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 1.04, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.1,
            colors: [
              AppTheme.accent.withValues(alpha: 0.10),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([_intro, _pulse]),
            builder: (context, _) {
              final t = _intro.value;
              final logoIn = Curves.elasticOut.transform(
                (t / 0.55).clamp(0.0, 1.0),
              );
              final ring = Curves.easeOutCubic.transform(
                ((t - 0.15) / 0.6).clamp(0.0, 1.0),
              );
              final titleIn = ((t - 0.45) / 0.4).clamp(0.0, 1.0);
              final subIn = Curves.easeOut.transform(
                ((t - 0.7) / 0.3).clamp(0.0, 1.0),
              );
              final glow = _pulse.value * ring;

              return Column(
                children: [
                  const Spacer(flex: 3),
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: CustomPaint(
                      painter: _RingPainter(progress: ring, spin: _pulse.value),
                      child: Center(
                        child: Transform.rotate(
                          angle: (1 - logoIn) * -0.6,
                          child: Transform.scale(
                            scale: 0.3 + 0.7 * logoIn,
                            child: Opacity(
                              opacity: (t / 0.2).clamp(0.0, 1.0),
                              child: PyPathLogo(size: 112, glow: glow),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  // "PyPath" typed in letter by letter.
                  ShaderMask(
                    shaderCallback: (rect) =>
                        AppTheme.primaryGradient.createShader(rect),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 'PyPath'.length; i++)
                          Opacity(
                            opacity: ((titleIn * 6) - i).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                12 * (1 - ((titleIn * 6) - i).clamp(0.0, 1.0)),
                              ),
                              child: Text(
                                'PyPath'[i],
                                style: textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: subIn,
                    child: Transform.translate(
                      offset: Offset(0, 10 * (1 - subIn)),
                      child: Text(
                        'Zero to AI Engineer',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  Opacity(
                    opacity: subIn,
                    child: const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppTheme.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Gradient arc that sweeps around the logo, with an orbiting spark.
class _RingPainter extends CustomPainter {
  final double progress; // 0..1 sweep
  final double spin; // 0..1 pulse value
  _RingPainter({required this.progress, required this.spin});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: c, radius: r);
    final sweep = 2 * math.pi * progress;
    final start = -math.pi / 2 + spin * 0.6;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: const [
          AppTheme.accent,
          AppTheme.secondary,
          AppColors.confettiAmber,
          AppTheme.accent,
        ],
        transform: GradientRotation(start),
      ).createShader(rect);
    canvas.drawArc(rect, start, sweep, false, paint);

    final end = start + sweep;
    final spark = c + Offset(math.cos(end) * r, math.sin(end) * r);
    canvas.drawCircle(
      spark,
      6,
      Paint()
        ..color = AppColors.sparkYellow.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(spark, 3, Paint()..color = AppColors.sparkYellow);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.spin != spin;
}

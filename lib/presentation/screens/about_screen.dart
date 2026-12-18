import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/pypath_logo.dart';

/// About PyPath: version, what's inside, credits.
///
/// Psst… tap the logo 7 times quickly.
class AboutScreen extends StatefulWidget {
  static const String routeName = '/about';
  const AboutScreen({super.key, this.clock});

  /// Time source for the tap counter (tests pass a fake one).
  final DateTime Function()? clock;

  /// Taps needed, and the most time allowed between two taps.
  static const int secretTaps = 7;
  static const Duration tapWindow = Duration(milliseconds: 800);

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  int _taps = 0;
  DateTime? _lastTap;

  void _onLogoTap() {
    final now = (widget.clock ?? DateTime.now)();
    final last = _lastTap;
    _taps = last != null && now.difference(last) <= AboutScreen.tapWindow
        ? _taps + 1
        : 1;
    _lastTap = now;
    if (_taps >= AboutScreen.secretTaps) {
      _taps = 0;
      _lastTap = null;
      showPakistanEasterEgg(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    Widget row(
      IconData icon,
      String title,
      String value, {
      IconData? valueIcon,
      Color? valueIconColor,
    }) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.accent),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: t.bodyMedium?.copyWith(color: AppTheme.textSecondary),
          ),
          if (valueIcon != null) ...[
            const SizedBox(width: 6),
            Icon(valueIcon, size: 18, color: valueIconColor),
          ],
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('About PyPath')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Center(
            child: GestureDetector(
              key: const ValueKey('about-logo'),
              onTap: _onLogoTap,
              child: const PyPathLogo(size: 96),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppInfo.name,
            textAlign: TextAlign.center,
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Zero to AI Engineer',
            textAlign: TextAlign.center,
            style: t.titleSmall?.copyWith(color: AppTheme.accent),
          ),
          const SizedBox(height: 6),
          Text(
            'Version ${AppInfo.version} (build ${AppInfo.build})',
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          Text(
            'A structured path from your first Python variable to building AI '
            'agents and getting hired — with lessons, quizzes, a glossary, '
            'notes and an AI tutor.',
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 20),
          Material(
            color: AppTheme.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: AppTheme.cardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  row(Icons.layers_rounded, 'Phases', '10'),
                  row(Icons.menu_book_rounded, 'Topics', '74'),
                  row(Icons.cloud_off_rounded, 'Works offline', 'Yes'),
                  row(Icons.auto_awesome_rounded, 'AI tutor', 'Google Gemini'),
                  row(
                    Icons.flutter_dash,
                    'Made with',
                    'Flutter',
                    valueIcon: Icons.favorite_rounded,
                    valueIconColor: AppTheme.accent,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppInfo.name,
              applicationVersion: AppInfo.version,
              applicationIcon: const Padding(
                padding: EdgeInsets.all(8),
                child: PyPathLogo(size: 48),
              ),
            ),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Open-source licenses'),
          ),
          const SizedBox(height: 8),
          Text(
            'Your progress stays on your device. Fonts: Poppins & JetBrains Mono (OFL).',
            textAlign: TextAlign.center,
            style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

/// "Made with love in Pakistan" — the hidden About-screen surprise.
Future<void> showPakistanEasterEgg(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Easter egg',
    barrierColor: Colors.black.withValues(alpha: 0.8),
    transitionDuration: const Duration(milliseconds: 450),
    transitionBuilder: (_, a, _, child) => ScaleTransition(
      scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
      child: child,
    ),
    pageBuilder: (ctx, _, _) {
      final t = Theme.of(ctx).textTheme;
      const green = AppColors.pakistanGreen;
      return Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: ConfettiBurst(particleCount: 120)),
          ),
          Material(
            color: Colors.transparent,
            child: Container(
              key: const ValueKey('easter-egg'),
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.pakistanGreenLight, green],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.8),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.35),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Swing(
                    infinite: true,
                    duration: const Duration(milliseconds: 1800),
                    child: const _PakistanFlag(key: ValueKey('pk-flag')),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    label: 'Made with love in Pakistan',
                    excludeSemantics: true,
                    child: Row(
                      key: const ValueKey('made-in-pakistan'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Made with ',
                            style: t.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        HeartBeat(
                          infinite: true,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 26,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ' in Pakistan',
                            style: t.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      'Pakistan ka Python developer ban raha hai!',
                      textAlign: TextAlign.center,
                      style: t.titleMedium?.copyWith(
                        color: AppColors.mint,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.code_rounded,
                        size: 24,
                        color: AppColors.pythonYellow,
                      ),
                      SizedBox(width: 10),
                      Icon(
                        Icons.favorite_rounded,
                        size: 22,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 10),
                      Icon(
                        Icons.favorite_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Zindabad!'),
                        SizedBox(width: 6),
                        Icon(Icons.celebration_rounded, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// A small drawn flag of Pakistan (white band, green field, crescent and
/// star): renders the same on every platform, unlike the flag emoji.
class _PakistanFlag extends StatelessWidget {
  const _PakistanFlag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(width: 27, color: Colors.white),
          Expanded(
            child: Container(
              color: AppColors.pakistanGreen,
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: -0.6,
                    child: const Icon(
                      Icons.nightlight_round,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const Positioned(
                    right: 14,
                    top: 14,
                    child: Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

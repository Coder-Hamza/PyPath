import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/onboarding_art.dart';
import 'home_screen.dart';
import '../widgets/glass.dart';

/// 3-step first-run flow: welcome → how it works → your profile.
class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  /// Called after the goal is saved. Defaults to replacing with Home.
  final VoidCallback? onFinished;

  const OnboardingScreen({super.key, this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;
  int? _minutes = UserPrefsService.defaultDailyGoal;
  LearningGoal? _goal;
  PythonLevel? _level;
  bool _saving = false;
  final _name = TextEditingController();

  static const _pageCount = 3;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOutCubic,
  );

  Future<void> _finish() async {
    if (_minutes == null || _goal == null || _saving) return;
    setState(() => _saving = true);
    await context.read<UserPrefsService>().completeOnboarding(
      dailyGoalMinutes: _minutes!,
      learningGoal: _goal!,
      username: _name.text,
      pythonLevel: _level,
    );
    if (!mounted) return;
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        settings: const RouteSettings(name: HomeScreen.routeName),
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const GlassBackground(child: HomeScreen()),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pageCount - 1;
    final canFinish = _minutes != null && _goal != null;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.2,
            colors: [
              AppTheme.accent.withValues(alpha: 0.10),
              Colors.transparent,
            ],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: StarField()),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      opacity: isLast ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: isLast ? null : () => _goTo(_pageCount - 1),
                        child: const Text('Skip'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (p) => setState(() => _page = p),
                      children: [
                        const _WelcomePage(),
                        const _HowItWorksPage(),
                        _ProfilePage(
                          nameController: _name,
                          minutes: _minutes,
                          goal: _goal,
                          level: _level,
                          onMinutes: (m) => setState(() => _minutes = m),
                          onGoal: (g) => setState(() => _goal = g),
                          onLevel: (l) => setState(() => _level = l),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _pageCount; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: i == _page ? 26 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _page
                                      ? AppTheme.accent
                                      : AppTheme.cardBorder,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: _page == 0
                              ? GlowButton(
                                  key: const ValueKey('onboarding-next'),
                                  label: 'Start Your Journey',
                                  onPressed: () => _goTo(1),
                                )
                              : ElevatedButton(
                                  key: const ValueKey('onboarding-next'),
                                  onPressed: isLast
                                      ? (canFinish && !_saving ? _finish : null)
                                      : () => _goTo(_page + 1),
                                  child: isLast
                                      ? const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text("Let's Start!"),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.rocket_launch_rounded,
                                              size: 18,
                                            ),
                                          ],
                                        )
                                      : const Text('Next'),
                                ),
                        ),
                        if (isLast && !canFinish) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Pick your daily time and goal to continue',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppTheme.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page 1: welcome — snake logo, typewriter, star field
// ---------------------------------------------------------------------------

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = context.read<ProgressService>().totalTopics;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 4),
          ZoomIn(
            duration: const Duration(milliseconds: 700),
            child: const SnakeLogo(size: 210),
          ),
          const SizedBox(height: 18),
          FadeInUp(
            duration: const Duration(milliseconds: 600),
            child: Text(
              'Welcome to PyPath',
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TypewriterText(
            phrases: const ['Learn Python.', 'Build AI.', 'Get Hired.'],
            style: textTheme.titleLarge?.copyWith(
              color: AppTheme.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          FadeInUp(
            delay: const Duration(milliseconds: 150),
            duration: const Duration(milliseconds: 600),
            child: ShaderMask(
              shaderCallback: (r) => AppTheme.primaryGradient.createShader(r),
              child: Text(
                'Learn Python from Zero to AI Engineer',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            duration: const Duration(milliseconds: 600),
            child: Text(
              '$total topics, quizzes, and AI tutor — all in one app',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page 2: how it works — cards with mock screenshots slide in one by one
// ---------------------------------------------------------------------------

class _HowItWorksPage extends StatelessWidget {
  const _HowItWorksPage();

  static const _steps = [
    (
      'Learn',
      'Read each concept with real-world analogies and code examples.',
      AppTheme.accent,
      Icons.menu_book_rounded,
    ),
    (
      'Quiz',
      'Test your knowledge with quick questions — earn XP for every pass.',
      AppTheme.secondary,
      Icons.quiz_rounded,
    ),
    (
      'Unlock',
      'Pass every topic to unlock the next phase and earn a certificate.',
      AppTheme.success,
      Icons.workspace_premium_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Text(
            'How it works',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Three simple steps, repeated until you are job-ready',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < _steps.length; i++)
            SlideInRight(
              delay: Duration(milliseconds: 120 + 260 * i),
              duration: const Duration(milliseconds: 550),
              from: 260,
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _steps[i].$3.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    _MockScreenshot(color: _steps[i].$3, icon: _steps[i].$4),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}. ${_steps[i].$1}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _steps[i].$3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _steps[i].$2,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ],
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

/// A tiny "phone screenshot" placeholder: coloured screen, icon, skeleton lines.
class _MockScreenshot extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _MockScreenshot({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    Widget line(double w) => Container(
      width: w,
      height: 4,
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return Container(
      width: 60,
      height: 100,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder, width: 2),
      ),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.85),
              color.withValues(alpha: 0.35),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const Spacer(),
            line(36),
            line(28),
            line(32),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page 3: your profile — name, level, daily time, goal
// ---------------------------------------------------------------------------

class _ProfilePage extends StatelessWidget {
  final TextEditingController nameController;
  final int? minutes;
  final LearningGoal? goal;
  final PythonLevel? level;
  final ValueChanged<int> onMinutes;
  final ValueChanged<LearningGoal> onGoal;
  final ValueChanged<PythonLevel> onLevel;

  const _ProfilePage({
    required this.nameController,
    required this.minutes,
    required this.goal,
    required this.level,
    required this.onMinutes,
    required this.onGoal,
    required this.onLevel,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Your Profile',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Center(
            child: Text(
              'Tell us a little about you',
              style: textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Name with a live avatar.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: nameController,
            builder: (context, value, _) {
              final name = value.text.trim();
              return Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: name.isEmpty ? null : AppTheme.primaryGradient,
                      color: name.isEmpty ? AppTheme.card : null,
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: name.isEmpty
                          ? Icon(
                              AppGlyph.wave.icon,
                              key: const ValueKey(''),
                              size: 26,
                              color: AppGlyph.wave.color,
                            )
                          : Text(
                              name.characters.first.toUpperCase(),
                              key: ValueKey(name.characters.first),
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('onboarding-name'),
                      controller: nameController,
                      maxLength: UserPrefsService.maxUsernameLength,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'What should we call you?',
                        hintText: 'Your name (optional)',
                        counterText: '',
                        filled: true,
                        fillColor: AppTheme.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          label('Current Python level?'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.6,
            children: [
              for (final l in PythonLevel.values)
                _OptionTile(
                  key: ValueKey('level-${l.name}'),
                  selected: level == l,
                  onTap: () => onLevel(l),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(l.icon, size: 20, color: l.color),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l.label,
                          textAlign: TextAlign.center,
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: level == null
                ? const SizedBox(width: double.infinity)
                : Container(
                    key: const ValueKey('level-welcome'),
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(level!.icon, size: 18, color: level!.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            level!.welcome,
                            style: textTheme.bodySmall?.copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 22),
          label('How many minutes per day can you study?'),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            childAspectRatio: 1.15,
            children: [
              for (final m in UserPrefsService.dailyGoalOptions)
                _OptionTile(
                  key: ValueKey('minutes-$m'),
                  selected: minutes == m,
                  onTap: () => onMinutes(m),
                  child: Text(
                    UserPrefsService.dailyGoalLabel(m),
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          label("What's your goal?"),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.3,
            children: [
              for (final g in LearningGoal.values)
                _OptionTile(
                  key: ValueKey('goal-${g.name}'),
                  selected: goal == g,
                  onTap: () => onGoal(g),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlyphBadge(icon: g.icon, color: g.color, size: 28),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          g.label,
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _OptionTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.03 : 1,
      duration: const Duration(milliseconds: 200),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.accent.withValues(alpha: 0.16)
                : AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppTheme.accent : AppTheme.cardBorder,
              width: selected ? 1.8 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.25),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/content/tips_data.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/phase_model.dart';
import '../../services/daily_challenge_service.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import '../screens/daily_challenge_screen.dart';
import '../screens/roadmap_screen.dart' show formatMinutes, minutesLeft;
import '../screens/topic_screen.dart';
import 'app_icons.dart';
import 'difficulty_badge.dart';
import 'motion.dart';

/// Bolt + "Challenge Available!" — shown until today's challenge is done.
class ChallengeBanner extends StatelessWidget {
  const ChallengeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DailyChallengeService>();
    if (service.completedToday) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        child: Material(
          key: const ValueKey('challenge-banner'),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.challengeOrange, AppColors.challengePink],
              ),
            ),
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(
                    name: DailyChallengeScreen.routeName,
                  ),
                  builder: (_) => const DailyChallengeScreen(),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Challenge Available!  '),
                            iconSpan(
                              service.today.type.icon,
                              color: Colors.white,
                              size: 16,
                            ),
                            TextSpan(
                              text:
                                  ' ${service.today.type.label} • +${DailyChallengeService.xpPerChallenge} XP',
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// For complete beginners: a big "Start Here →" pointing at Phase 1.
class StartHereCard extends StatelessWidget {
  final VoidCallback onStart;
  const StartHereCard({super.key, required this.onStart});

  /// Shown to complete beginners until Phase 1 is finished.
  static bool shouldShow(UserPrefsService prefs, ProgressService progress) =>
      prefs.pythonLevel == PythonLevel.beginner &&
      !progress.isPhaseCompleted(1);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final started = context.watch<ProgressService>().completedTopicsCount > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const ValueKey('start-here'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              AppTheme.success.withValues(alpha: 0.22),
              AppTheme.accent.withValues(alpha: 0.12),
            ],
          ),
          border: Border.all(color: AppTheme.success.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            const GlyphBadge(
              icon: Icons.egg_rounded,
              color: AppColors.success,
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    started
                        ? 'Keep going with the basics'
                        : 'New to Python? Start here!',
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Phase 1: Python Foundations — no experience needed.',
                    style: t.bodySmall?.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
              child: const Text('Start Here →'),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Continue Learning" — shown while today has no study yet.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    if (progress.studiedToday) return const SizedBox.shrink();
    final topic = progress.continueTopic;
    final phase = progress.phaseById(progress.phaseIdForTopic(topic.id));
    final isLast = progress.lastTopic?.id == topic.id;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        child: Material(
          color: AppTheme.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppTheme.accent.withValues(alpha: 0.5)),
          ),
          child: InkWell(
            key: const ValueKey('continue-learning'),
            borderRadius: BorderRadius.circular(20),
            onTap: () => TopicScreen.open(context, topic.id),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLast ? 'Continue Learning' : 'Up next',
                          style: t.labelSmall?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          topic.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Phase ${phase.id} • ~${topic.estimatedMinutes} min • '
                          "you haven't studied today yet",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tip of the day for the current phase (rotates daily).
class TipOfTheDayCard extends StatelessWidget {
  const TipOfTheDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final phase = context.watch<ProgressService>().currentPhase;
    final tip = TipsData.tipFor(phase.id, DateTime.now());
    final t = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('tip-of-the-day'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlyphBadge.of(AppGlyph.tip, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tip of the day • Phase ${phase.id}',
                  style: t.labelSmall?.copyWith(
                    color: AppTheme.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(tip, style: t.bodySmall?.copyWith(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Long-press preview of a phase: description, topics and progress.
Future<void> showPhasePreview(
  BuildContext context,
  PhaseModel phase, {
  required VoidCallback onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final t = Theme.of(ctx).textTheme;
      final left = minutesLeft(phase);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) => ListView(
          key: const ValueKey('phase-preview'),
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Row(
              children: [
                Icon(phase.icon, color: phase.difficulty.color, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Phase ${phase.id}: ${phase.title}',
                    style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DifficultyBadge(difficulty: phase.difficulty),
                Text(
                  '${phase.completedTopics}/${phase.totalTopics} topics • ${phase.progressPercent}%',
                  style: t.labelMedium,
                ),
                IconText(
                  phase.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.timer_rounded,
                  phase.isCompleted ? 'Done' : '${formatMinutes(left)} left',
                  iconColor: phase.isCompleted ? AppTheme.success : null,
                  style: t.labelMedium?.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              phase.description,
              style: t.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            for (final topic in phase.topics)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  topic.isCompleted
                      ? Icons.check_circle_rounded
                      : phase.isLocked
                      ? Icons.lock_outline_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: topic.isCompleted
                      ? AppTheme.success
                      : AppTheme.textMuted,
                  size: 20,
                ),
                title: Text(topic.title),
                trailing: Text(
                  '${topic.estimatedMinutes}m',
                  style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
                ),
              ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                onOpen();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              icon: Icon(
                phase.isLocked
                    ? Icons.lock_rounded
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(
                phase.isLocked
                    ? 'Locked — finish Phase ${phase.id - 1}'
                    : 'Open phase',
              ),
            ),
          ],
        ),
      );
    },
  );
}

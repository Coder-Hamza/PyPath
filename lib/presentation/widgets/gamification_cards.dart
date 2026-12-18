import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/day.dart';
import '../../domain/models/xp_level.dart';
import '../../services/daily_challenge_service.dart';
import '../../services/revision_service.dart';
import '../../services/xp_service.dart';
import '../screens/daily_challenge_screen.dart';
import '../screens/quiz_screen.dart';
import 'app_icons.dart';
import 'celebration_overlay.dart';
import 'motion.dart';

BoxDecoration _cardDecoration({Color? border}) => BoxDecoration(
  color: AppTheme.card,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: border ?? AppTheme.cardBorder),
);

/// Level name + icon, XP bar to the next level and total XP.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = context.watch<XpService>();
    final total = xp.totalXp;
    final level = xp.level;
    final next = level.next;
    final t = Theme.of(context).textTheme;

    return Pressable(child: _body(context, xp, total, level, next, t));
  }

  Widget _body(
    BuildContext context,
    XpService xp,
    int total,
    XpLevel level,
    XpLevel? next,
    TextTheme t,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('level-card'),
        borderRadius: BorderRadius.circular(20),
        onTap: () => showXpSheet(context),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(
            border: AppTheme.secondary.withValues(alpha: 0.5),
          ),
          child: Row(
            children: [
              GlyphBadge(
                icon: level.icon,
                color: level.color,
                size: 52,
                circle: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Lv ${level.number} • ${level.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        CountUpText(
                          total,
                          key: const ValueKey('total-xp'),
                          suffix: ' XP',
                          from: total,
                          style: t.labelLarge?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: level.progressFor(total)),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          color: AppTheme.secondary,
                          backgroundColor: AppTheme.cardBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      next == null
                          ? TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Max level reached — legend! ',
                                ),
                                iconSpan(
                                  AppGlyph.trophy.icon,
                                  color: AppGlyph.trophy.color,
                                  size: 14,
                                ),
                              ],
                            )
                          : TextSpan(
                              children: [
                                TextSpan(
                                  text: '${level.xpToNext(total)} XP to ',
                                ),
                                iconSpan(
                                  next.icon,
                                  color: next.color,
                                  size: 14,
                                ),
                                TextSpan(text: next.title),
                              ],
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet: XP breakdown, how to earn XP and every level.
void showXpSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final xp = context.watch<XpService>();
      final b = xp.breakdown;
      final t = Theme.of(context).textTheme;
      Widget line(
        String label,
        String value, {
        bool bold = false,
        AppGlyph? glyph,
      }) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            if (glyph != null) ...[
              Icon(glyph.icon, size: 18, color: glyph.color),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(label, style: t.bodyMedium)),
            Text(
              value,
              style: t.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: bold ? AppTheme.accent : null,
              ),
            ),
          ],
        ),
      );
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Your XP',
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            line('Topics completed', '${b.topics}', glyph: AppGlyph.lesson),
            line(
              'Quiz scores (best per topic)',
              '${b.quizzes}',
              glyph: AppGlyph.brain,
            ),
            line('Phases completed', '${b.phases}', glyph: AppGlyph.finish),
            line('7-day streaks', '${b.streaks}', glyph: AppGlyph.streak),
            line('Daily challenges', '${b.challenges}', glyph: AppGlyph.target),
            const Divider(),
            line('Total', '${b.total} XP', bold: true),
            const SizedBox(height: 16),
            Text(
              'How to earn XP',
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              '• Complete a topic: +${XpService.topicXp}\n'
              '• Quiz 50%+: +10 • 80%+: +20 • 100%: +30 (best score per topic)\n'
              '• Daily challenge: +${DailyChallengeService.xpPerChallenge}\n'
              '• 7-day streak: +${XpService.streakXp}\n'
              '• Complete a phase: +${XpService.phaseXp}',
              style: t.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Levels',
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            for (final l in XpLevel.values)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: GlyphBadge(icon: l.icon, color: l.color, size: 34),
                title: Text(
                  l.title,
                  style: TextStyle(
                    fontWeight: l == xp.level
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: l == xp.level ? AppTheme.accent : null,
                  ),
                ),
                trailing: Text(
                  l.next == null
                      ? '${l.minXp}+ XP'
                      : '${l.minXp}–${l.next!.minXp - 1} XP',
                  style: t.labelMedium?.copyWith(color: AppTheme.textSecondary),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// The level-up celebration: confetti + bouncing badge.
Future<void> showLevelUpDialog(BuildContext context, XpLevel level) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Level up',
    barrierColor: Colors.black.withValues(alpha: 0.75),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, _, _) {
      final t = Theme.of(context).textTheme;
      return Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(child: IgnorePointer(child: ConfettiBurst())),
          Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZoomIn(
                  duration: const Duration(milliseconds: 600),
                  child: Pulse(
                    delay: const Duration(milliseconds: 600),
                    infinite: true,
                    child: Container(
                      width: 130,
                      height: 130,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.secondary.withValues(alpha: 0.6),
                            blurRadius: 40,
                          ),
                        ],
                      ),
                      child: Icon(level.icon, size: 68, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FadeInUp(
                  delay: const Duration(milliseconds: 250),
                  child: Text(
                    'LEVEL UP!',
                    style: t.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                ),
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Text(
                    'Level ${level.number}: ${level.title}',
                    style: t.titleMedium?.copyWith(color: AppTheme.accent),
                  ),
                ),
                const SizedBox(height: 24),
                FadeInUp(
                  delay: const Duration(milliseconds: 550),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: IconText(AppGlyph.celebrate.icon, 'Awesome!'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Today's challenge on the home screen.
class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DailyChallengeService>();
    final challenge = service.today;
    final done = service.completedToday;
    final t = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('daily-challenge-card'),
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            settings: const RouteSettings(name: DailyChallengeScreen.routeName),
            builder: (_) => const DailyChallengeScreen(),
          ),
        ),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(
            border: done
                ? AppTheme.success.withValues(alpha: 0.6)
                : AppTheme.warning.withValues(alpha: 0.6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlyphBadge(
                    icon: challenge.type.icon,
                    color: challenge.type.color,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Challenge",
                          style: t.labelSmall?.copyWith(
                            color: AppTheme.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          challenge.type.label,
                          style: t.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (done)
                    Chip(
                      label: Text('Done +${service.todayRecord!.xp} XP'),
                      avatar: const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.success,
                        size: 18,
                      ),
                      visualDensity: VisualDensity.compact,
                    )
                  else
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          settings: const RouteSettings(
                            name: DailyChallengeScreen.routeName,
                          ),
                          builder: (_) => const DailyChallengeScreen(),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(
                        '+${DailyChallengeService.xpPerChallenge} XP',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                challenge.type.description,
                style: t.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              ChallengeHistoryStrip(days: service.lastSevenDays, compact: true),
              if (service.streak > 0) ...[
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Challenge streak: ${service.streak} '),
                      iconSpan(
                        AppGlyph.streak.icon,
                        color: AppGlyph.streak.color,
                        size: 13,
                      ),
                      TextSpan(
                        text:
                            ' (${DailyChallengeService.streakBonusEvery - service.streak % DailyChallengeService.streakBonusEvery} '
                            'to the +${DailyChallengeService.streakBonusXp} XP bonus)',
                      ),
                    ],
                  ),
                  style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Due for Revision" on the home screen (hidden when nothing is scheduled).
class RevisionCard extends StatelessWidget {
  const RevisionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<RevisionService>();
    final due = service.dueToday;
    final t = Theme.of(context).textTheme;
    if (due.isEmpty &&
        service.scheduledCount == 0 &&
        service.totalRevisions == 0) {
      return const SizedBox.shrink();
    }

    final next = service.nextDue;
    return Container(
      key: const ValueKey('revision-card'),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
      decoration:
          _cardDecoration(
            border: due.isEmpty ? null : AppTheme.error.withValues(alpha: 0.75),
          ).copyWith(
            boxShadow: due.isEmpty
                ? null
                : [
                    BoxShadow(
                      color: AppTheme.error.withValues(alpha: 0.18),
                      blurRadius: 16,
                    ),
                  ],
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlyphBadge.of(AppGlyph.revision, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        due.isEmpty ? 'Revision' : 'Due for Revision',
                        style: t.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (due.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Badge(
                        key: const ValueKey('revision-due-badge'),
                        backgroundColor: AppTheme.error,
                        label: Text('${due.length}'),
                      ),
                    ],
                  ],
                ),
              ),
              if (service.revisionStreak > 0)
                IconText(
                  AppGlyph.repeat.icon,
                  '${service.revisionStreak}d',
                  style: t.labelMedium?.copyWith(color: AppTheme.accent),
                ),
              if (service.hasBadge) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: RevisionService.badgeLabel,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Consistent Reviewer',
                      style: t.labelSmall?.copyWith(
                        color: AppTheme.success,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (due.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
              child: Text(
                next == null
                    ? 'All caught up — ${service.masteredCount} topic(s) mastered'
                    : 'All caught up! Next revision: ${_dayLabel(next)}.',
                style: t.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
            )
          else
            for (final r in due.take(3))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  r.topic.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  r.daysOverdue > 0
                      ? '${r.label} • ${r.daysOverdue}d overdue'
                      : r.label,
                ),
                trailing: FilledButton.tonal(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(name: QuizScreen.routeName),
                      builder: (_) =>
                          QuizScreen(topicId: r.topic.id, revision: true),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Revise'),
                ),
              ),
          if (due.length > 3)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '+${due.length - 3} more due',
                style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
              ),
            ),
          if (!service.hasBadge && service.totalRevisions > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${service.totalRevisions}/${RevisionService.badgeThreshold} revisions to '
                '${RevisionService.badgeLabel}',
                style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
              ),
            ),
        ],
      ),
    );
  }

  static String _dayLabel(DateTime d) {
    final days = Day.between(DateTime.now(), d);
    if (days <= 1) return 'tomorrow';
    if (days < 7) return Day.weekday(d);
    return 'in $days days';
  }
}

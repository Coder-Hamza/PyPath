import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import 'app_icons.dart';
import 'motion.dart';

const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Flame icon + streak count pill for the home header. Tap → streak details.
class StreakChip extends StatelessWidget {
  const StreakChip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressService>();
    final streak = p.currentStreak;
    final active = streak > 0;
    return Tooltip(
      message: 'Study streak',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showStreakSheet(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: (active ? AppTheme.warning : AppTheme.textMuted).withValues(
              alpha: 0.14,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (active ? AppTheme.warning : AppTheme.textMuted)
                  .withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: active ? 1 : 0.4,
                child: active
                    ? const AnimatedFlame(size: 14)
                    : Icon(
                        AppGlyph.streak.icon,
                        size: 16,
                        color: AppTheme.textMuted,
                      ),
              ),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: active ? AppTheme.warning : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flame + "Week Warrior!" / "Month Master!" badge (nothing below 7 days).
class StreakBadge extends StatelessWidget {
  final EdgeInsets padding;
  const StreakBadge({super.key, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    final badge = context.watch<ProgressService>().streakBadge;
    if (badge == null) return const SizedBox.shrink();
    final isMonth = badge.startsWith('Month');
    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isMonth
                ? const [AppColors.flameOrange, AppColors.flameRed]
                : const [AppColors.flameAmber, AppColors.flameOrange],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.flameOrange.withValues(alpha: 0.35),
              blurRadius: 12,
            ),
          ],
        ),
        child: IconText(
          AppGlyph.streak.icon,
          badge,
          color: Colors.white,
          iconSize: 16,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Bar chart of minutes studied over the last 7 days, with the daily goal line.
class WeeklyProgressChart extends StatelessWidget {
  final double height;
  const WeeklyProgressChart({super.key, this.height = 150});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressService>();
    final goal = context.watch<UserPrefsService>().dailyGoalMinutes;
    final days = p.lastSevenDays;
    final maxMinutes = days.map((d) => d.minutes).fold<int>(0, math.max);
    final maxY = (math.max(maxMinutes, goal) * 1.25).ceilToDouble();
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: AppTheme.textSecondary);

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox.shrink();
                  final d = days[i];
                  final isToday = i == days.length - 1;
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 6,
                    child: d.frozen
                        ? Icon(
                            AppGlyph.freeze.icon,
                            size: 14,
                            color: AppGlyph.freeze.color,
                          )
                        : Text(
                            _weekdayLetters[d.day.weekday - 1],
                            style: labelStyle?.copyWith(
                              color: isToday ? AppTheme.accent : null,
                              fontWeight: isToday ? FontWeight.w700 : null,
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: goal.toDouble(),
                color: AppTheme.success.withValues(alpha: 0.6),
                strokeWidth: 1.2,
                dashArray: [5, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: labelStyle?.copyWith(
                    color: AppTheme.success,
                    fontSize: 10,
                  ),
                  labelResolver: (_) => 'goal ${goal}m',
                ),
              ),
            ],
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppTheme.surface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final d = days[group.x];
                final text = d.frozen
                    ? 'Streak freeze'
                    : '${d.minutes} min${d.studied && d.minutes == 0 ? ' (<1)' : ''}';
                return BarTooltipItem(
                  text,
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < days.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    // A visible stub for days studied under a minute.
                    toY: days[i].minutes > 0
                        ? days[i].minutes.toDouble()
                        : (days[i].studied ? maxY * 0.04 : 0),
                    width: 16,
                    borderRadius: BorderRadius.circular(6),
                    gradient: days[i].minutes >= goal
                        ? AppTheme.successGradient
                        : AppTheme.primaryGradient,
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: AppTheme.background.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
          ],
        ),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }
}

/// Home card: "This week" chart + today's goal progress.
class WeeklyProgressCard extends StatelessWidget {
  const WeeklyProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressService>();
    final goal = context.watch<UserPrefsService>().dailyGoalMinutes;
    final textTheme = Theme.of(context).textTheme;
    final today = p.minutesToday;
    final weekTotal = p.lastSevenDays.fold<int>(0, (s, d) => s + d.minutes);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: AppTheme.accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'This week',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$weekTotal min total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          today >= goal
              ? IconText(
                  AppGlyph.celebrate.icon,
                  'Daily goal reached today ($today/$goal min)',
                  iconColor: AppGlyph.celebrate.color,
                  style: textTheme.bodySmall?.copyWith(color: AppTheme.success),
                )
              : Text(
                  'Today: $today/$goal min of your daily goal',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
          const SizedBox(height: 12),
          const WeeklyProgressChart(),
        ],
      ),
    );
  }
}

/// Bottom sheet with streak details: current, best, freeze and the chart.
Future<void> showStreakSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.surface,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: _StreakDetails(),
      ),
    ),
  );
}

class _StreakDetails extends StatelessWidget {
  const _StreakDetails();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressService>();
    final info = p.streakInfo;
    final textTheme = Theme.of(context).textTheme;

    Widget stat(AppGlyph glyph, String value, String label) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            GlyphBadge.of(glyph, size: 34, circle: true),
            const SizedBox(height: 4),
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Your streak',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            const StreakBadge(),
          ],
        ),
        const SizedBox(height: 4),
        p.studiedToday
            ? IconText.of(
                AppGlyph.done,
                'You studied today — streak safe',
                style: textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              )
            : Text(
                info.current > 0
                    ? 'Open any lesson today to keep your streak alive!'
                    : 'Open a lesson to start a new streak.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
        const SizedBox(height: 16),
        Row(
          children: [
            stat(AppGlyph.streak, '${info.current}', 'Current'),
            const SizedBox(width: 10),
            stat(AppGlyph.trophy, '${p.bestStreak}', 'Best'),
            const SizedBox(width: 10),
            stat(
              info.freezeAvailable ? AppGlyph.freeze : AppGlyph.freezeUsed,
              info.freezeAvailable ? '1 left' : 'Used',
              'Freeze',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                AppGlyph.freeze.icon,
                size: 18,
                color: AppGlyph.freeze.color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Streak freeze: miss a single day and your streak survives. '
                  'You get 1 freeze per week (Mon–Sun); missing 2 days in a row '
                  'resets the streak.',
                  style: textTheme.bodySmall?.copyWith(height: 1.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Last 7 days (minutes)',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        const WeeklyProgressChart(height: 160),
      ],
    );
  }
}

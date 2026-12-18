import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/notification_service.dart';
import '../../services/progress_service.dart';
import '../../services/report_service.dart';
import '../../services/user_prefs_service.dart';
import '../widgets/data_actions.dart';
import '../widgets/reminder_sheet.dart';
import 'about_screen.dart';
import 'progress_card_screen.dart';
import 'quiz_screen.dart';
import 'reports_screen.dart';
import 'review_list_screen.dart';

/// Settings: profile, AI key, goals, quiz, appearance, reminder, data, about.
class SettingsScreen extends StatefulWidget {
  static const String routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name = TextEditingController(
    text: context.read<UserPrefsService>().username,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<UserPrefsService>();
    final reminder = context.watch<NotificationService>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const _SectionTitle(icon: Icons.person_rounded, title: 'Profile'),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const ValueKey('settings-username'),
                  controller: _name,
                  maxLength: UserPrefsService.maxUsernameLength,
                  textCapitalization: TextCapitalization.words,
                  onChanged: prefs.setUsername,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    hintText:
                        'Shown in the home greeting and on your progress card',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: InputBorder.none,
                  ),
                ),
                Text('Python level', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final l in PythonLevel.values)
                      ChoiceChip(
                        key: ValueKey('settings-level-${l.name}'),
                        avatar: Icon(l.icon, size: 18, color: l.color),
                        label: Text(l.label),
                        selected: prefs.pythonLevel == l,
                        onSelected: (_) => prefs.setPythonLevel(l),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle(icon: Icons.flag_rounded, title: 'Study goals'),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daily study time',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '≈ ${(prefs.dailyGoalMinutes / 15).clamp(1, 4).round()} topic'
                        '${prefs.dailyGoalMinutes >= 30 ? 's' : ''} a day',
                        textAlign: TextAlign.right,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppTheme.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final m in UserPrefsService.dailyGoalOptions) ...[
                      Expanded(
                        child: _GoalTile(
                          minutes: m,
                          selected: prefs.dailyGoalMinutes == m,
                          onTap: () => prefs.setDailyGoal(m),
                        ),
                      ),
                      if (m != UserPrefsService.dailyGoalOptions.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Text('Your goal', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in LearningGoal.values)
                      ChoiceChip(
                        avatar: Icon(g.icon, size: 18, color: g.color),
                        label: Text(g.label),
                        selected: prefs.learningGoal == g,
                        onSelected: (_) => prefs.setLearningGoal(g),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle(icon: Icons.quiz_rounded, title: 'Quiz'),
          _Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const ValueKey('settings-timer'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(
                    Icons.timer_outlined,
                    color: AppTheme.accent,
                  ),
                  title: const Text('Question timer'),
                  subtitle: Text(
                    prefs.challengeMode
                        ? 'Always on in Challenge Mode'
                        : '${QuizScreen.secondsPerQuestion} seconds per question',
                  ),
                  value: prefs.quizTimerOn,
                  onChanged: prefs.challengeMode ? null : prefs.setTimerEnabled,
                ),
                SwitchListTile(
                  key: const ValueKey('settings-challenge'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.flameOrange,
                  ),
                  title: const Text('Challenge Mode'),
                  subtitle: const Text(
                    'Shuffled questions, no hints, timer on',
                  ),
                  value: prefs.challengeMode,
                  onChanged: prefs.setChallengeMode,
                ),
                SwitchListTile(
                  key: const ValueKey('settings-haptics'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(
                    Icons.vibration_rounded,
                    color: AppTheme.secondary,
                  ),
                  title: const Text('Answer feedback'),
                  subtitle: const Text(
                    'Soft tap when right, double buzz when wrong',
                  ),
                  value: prefs.hapticsEnabled,
                  onChanged: prefs.setHapticsEnabled,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.flag_rounded,
                    color: AppTheme.error,
                  ),
                  title: const Text('Review list'),
                  subtitle: Text(
                    '${context.watch<ProgressService>().difficultCount} topic(s) marked difficult',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(
                        name: ReviewListScreen.routeName,
                      ),
                      builder: (_) => const ReviewListScreen(),
                    ),
                  ),
                ),
                ListTile(
                  key: const ValueKey('settings-reports'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.report_outlined,
                    color: AppTheme.warning,
                  ),
                  title: const Text('Reported problems'),
                  subtitle: Text(
                    '${context.watch<ReportService?>()?.count ?? 0} quiz question(s) reported',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(
                        name: ReportsScreen.routeName,
                      ),
                      builder: (_) => const ReportsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle(
            icon: Icons.palette_outlined,
            title: 'Appearance',
          ),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lesson text size', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                SegmentedButton<LessonTextSize>(
                  key: const ValueKey('settings-text-size'),
                  showSelectedIcon: false,
                  segments: [
                    for (final size in LessonTextSize.values)
                      ButtonSegment(value: size, label: Text(size.label)),
                  ],
                  selected: {prefs.textSize},
                  onSelectionChanged: (v) => prefs.setTextSize(v.first),
                ),
                const SizedBox(height: 8),
                Text(
                  'Preview: Python is easy to read.',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize:
                        (textTheme.bodyMedium?.fontSize ?? 14) *
                        prefs.textSize.scale,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Text('Theme', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final v in AppThemeVariant.values) ...[
                      Expanded(
                        child: _ThemeTile(
                          variant: v,
                          selected: prefs.themeVariant == v,
                          onTap: () => prefs.setThemeVariant(v),
                        ),
                      ),
                      if (v != AppThemeVariant.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle(
            icon: Icons.notifications_active_outlined,
            title: 'Reminder',
          ),
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm_rounded, color: AppTheme.accent),
              title: const Text('Daily reminder'),
              subtitle: Text(
                reminder.enabled ? 'On • ${reminder.timeLabel}' : 'Off',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showReminderSheet(context),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle(icon: Icons.storage_rounded, title: 'Your data'),
          _Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.ios_share_rounded,
                    color: AppTheme.accent,
                  ),
                  title: const Text('Export progress'),
                  subtitle: const Text('Share a text report of your progress'),
                  onTap: () => shareProgressReport(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.badge_rounded,
                    color: AppTheme.secondary,
                  ),
                  title: const Text('My Progress Card'),
                  subtitle: const Text('Share your progress as an image'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      settings: const RouteSettings(
                        name: ProgressCardScreen.routeName,
                      ),
                      builder: (_) => const ProgressCardScreen(),
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.save_alt_rounded,
                    color: AppTheme.success,
                  ),
                  title: const Text('Back up now'),
                  subtitle: const Text(
                    'Saved automatically as a JSON file on this device',
                  ),
                  onTap: () => backupNow(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restore_rounded,
                    color: AppTheme.warning,
                  ),
                  title: const Text('Restore from backup'),
                  onTap: () => restoreBackup(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restart_alt_rounded,
                    color: AppTheme.error,
                  ),
                  title: const Text('Reset progress'),
                  subtitle: const Text(
                    'Bookmarks, notes and settings are kept',
                  ),
                  onTap: () => confirmResetProgress(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.info_outline_rounded,
                color: AppTheme.accent,
              ),
              title: const Text('About PyPath'),
              subtitle: Text('Version ${AppInfo.version} • Made with Flutter'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: AboutScreen.routeName),
                  builder: (_) => const AboutScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final int minutes;
  final bool selected;
  final VoidCallback onTap;
  const _GoalTile({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final icon = switch (minutes) {
      15 => Icons.spa_rounded,
      30 => Icons.directions_walk_rounded,
      45 => Icons.directions_run_rounded,
      _ => Icons.rocket_launch_rounded,
    };
    return InkWell(
      key: ValueKey('goal-tile-$minutes'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.accent.withValues(alpha: 0.16)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.accent : AppTheme.cardBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppTheme.accent : AppTheme.textSecondary,
            ),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                UserPrefsService.dailyGoalLabel(minutes),
                style: t.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final AppThemeVariant variant;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeTile({
    required this.variant,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(variant);
    return InkWell(
      key: ValueKey('theme-${variant.name}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.accent : palette.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 28,
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 30,
                height: 6,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(
                variant.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppTheme.accent,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.accent),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    // Material (not a coloured box) so ListTile ink splashes stay visible.
    return Material(
      color: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppTheme.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

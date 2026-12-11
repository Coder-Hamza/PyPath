import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notification_service.dart';

/// Opens the daily-reminder settings as a bottom sheet.
Future<void> showReminderSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _ReminderSheet(),
  );
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  bool _busy = false;

  Future<void> _toggle(bool value) async {
    final service = context.read<NotificationService>();
    setState(() => _busy = true);
    if (value) {
      final result = await service.enable(service.time);
      if (mounted) _showResult(result, service);
    } else {
      await service.disable();
      if (mounted) _snack('Daily reminder turned off.');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickTime() async {
    final service = context.read<NotificationService>();
    final picked = await showTimePicker(
      context: context,
      initialTime: service.time,
      helpText: 'Daily reminder time',
    );
    if (picked == null || !mounted) return;
    setState(() => _busy = true);
    final result = await service.enable(picked);
    if (mounted) {
      _showResult(result, service);
      setState(() => _busy = false);
    }
  }

  void _showResult(ReminderResult result, NotificationService service) {
    switch (result) {
      case ReminderResult.scheduled:
        _snack('Reminder set for ${service.timeLabel} every day ⏰');
      case ReminderResult.permissionDenied:
        _snack('Notification permission denied. Enable it in system settings.');
      case ReminderResult.unsupported:
        _snack('Daily reminders work on Android and iOS devices.');
      case ReminderResult.failed:
        _snack('Could not schedule the reminder. Please try again.');
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<NotificationService>();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Reminder',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'A small nudge every day keeps your streak alive.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (!service.isSupported)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Daily reminders are available on Android and iOS. '
                        'Install the app on your phone to use them.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: service.enabled,
                    onChanged: _busy || !service.isSupported ? null : _toggle,
                    activeThumbColor: AppTheme.accent,
                    title: const Text('Remind me to study'),
                    subtitle: Text(
                      service.enabled ? 'On — every day' : 'Off',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    enabled: !_busy && service.isSupported,
                    onTap: _pickTime,
                    leading: const Icon(
                      Icons.schedule_rounded,
                      color: AppTheme.accent,
                    ),
                    title: const Text('Reminder time'),
                    trailing: Text(
                      service.timeLabel,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w700,
                      ),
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

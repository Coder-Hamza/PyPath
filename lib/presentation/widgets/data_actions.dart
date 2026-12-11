import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../services/backup_service.dart';
import '../../services/certificate_service.dart';
import '../../services/daily_challenge_service.dart';
import '../../services/glossary_service.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../../services/revision_service.dart';
import '../../services/snippet_service.dart';
import '../../services/user_prefs_service.dart';

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Asks for confirmation, then resets learning progress (bookmarks, notes
/// and settings are kept).
Future<void> confirmResetProgress(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reset progress?'),
      content: const Text(
        'This clears completed topics, quiz scores and history, unlocked '
        'phases, your streak, study time, XP, daily challenges and revisions. '
        'Bookmarks, notes, snippets, certificates and settings are kept. '
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppTheme.error),
          child: const Text('Reset'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final challenges = context.read<DailyChallengeService>();
  final revisions = context.read<RevisionService>();
  await context.read<ProgressService>().resetProgress();
  await challenges.reset();
  await revisions.reset();
  if (context.mounted) _snack(context, 'Progress reset. Fresh start!');
}

/// Shares the plain-text progress report (share sheet / clipboard apps).
Future<void> shareProgressReport(BuildContext context) async {
  final report = BackupService.progressReport(
    context.read<ProgressService>(),
    context.read<UserPrefsService>(),
  );
  try {
    await SharePlus.instance.share(
      ShareParams(text: report, subject: 'My PyPath progress'),
    );
  } catch (_) {
    if (context.mounted) {
      _snack(context, 'Sharing is not available on this device.');
    }
  }
}

/// Writes the local JSON backup now.
Future<void> backupNow(BuildContext context) async {
  final file = await context.read<BackupService>().writeBackup();
  if (!context.mounted) return;
  _snack(
    context,
    file == null
        ? 'Local backup is not available on this platform.'
        : 'Backup saved on this device ✓',
  );
}

/// Restores the local JSON backup after confirmation, then reloads data.
Future<void> restoreBackup(BuildContext context) async {
  final backup = context.read<BackupService>();
  if (!await backup.hasBackup()) {
    if (context.mounted) _snack(context, 'No backup found on this device yet.');
    return;
  }
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Restore backup?'),
      content: const Text(
        'Your progress, notes, bookmarks and settings will be replaced with '
        'the last backup saved on this device.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Restore'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final progress = context.read<ProgressService>();
  final prefs = context.read<UserPrefsService>();
  final notes = context.read<NotesService>();
  final glossary = context.read<GlossaryService>();
  final snippets = context.read<SnippetService>();
  final challenges = context.read<DailyChallengeService>();
  final revisions = context.read<RevisionService>();
  final certificates = context.read<CertificateService>();
  final restored = await backup.restore();
  if (restored) {
    await progress.reload();
    await prefs.reload();
    await notes.init();
    await glossary.init();
    await snippets.reload();
    await challenges.reload();
    await revisions.reload();
    await certificates.reload();
  }
  if (context.mounted) {
    _snack(
      context,
      restored ? 'Backup restored ✓' : 'The backup file could not be read.',
    );
  }
}

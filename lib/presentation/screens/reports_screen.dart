import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../services/progress_service.dart';
import '../../services/report_service.dart';
import '../widgets/empty_state.dart';

/// Settings → Reported problems: quiz questions flagged with "Report a problem".
class ReportsScreen extends StatelessWidget {
  static const String routeName = '/reports';
  const ReportsScreen({super.key});

  Future<void> _share(BuildContext context, ReportService service) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: service.exportText(),
          subject: 'PyPath quiz problems',
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sharing is not available here.')),
        );
      }
    }
  }

  Future<void> _clear(BuildContext context, ReportService service) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all reports?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) await service.clear();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ReportService>();
    final progress = context.read<ProgressService>();
    final reports = service.reports;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Reported problems (${reports.length})'),
        actions: [
          if (reports.isNotEmpty) ...[
            IconButton(
              tooltip: 'Share reports',
              onPressed: () => _share(context, service),
              icon: const Icon(Icons.ios_share_rounded),
            ),
            IconButton(
              tooltip: 'Clear all',
              onPressed: () => _clear(context, service),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          ],
        ],
      ),
      body: reports.isEmpty
          ? const EmptyState(
              art: EmptyArt.search,
              title: 'No reports',
              message:
                  'Spotted a mistake in a quiz? Tap "Report a problem" under the '
                  'question — your reports are listed here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final r = reports[i];
                final topic = progress.topicExists(r.topicId)
                    ? progress.topicById(r.topicId).title
                    : r.topicId;
                return Material(
                  color: AppTheme.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: AppTheme.cardBorder),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                    title: Text(
                      r.question,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '$topic • ${r.reason.label}${r.note.isEmpty ? '' : '\n“${r.note}”'}',
                        style: t.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Delete report',
                      onPressed: () => service.remove(r.id),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

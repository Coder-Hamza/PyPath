import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../widgets/empty_state.dart';
import 'note_editor_screen.dart';
import 'topic_screen.dart';

/// Every topic that has a personal note, most recently edited first.
class NotesScreen extends StatelessWidget {
  static const String routeName = '/notes';
  const NotesScreen({super.key});

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes}m ago';
    if (d.inDays < 1) return '${d.inHours}h ago';
    if (d.inDays < 7) return '${d.inDays}d ago';
    return '${t.day}/${t.month}/${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesService>().allNotes;
    final progress = context.watch<ProgressService>();
    final valid = notes.where((n) => progress.topicExists(n.topicId)).toList();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
      body: valid.isEmpty
          ? const EmptyState(
              art: EmptyArt.notes,
              title: 'No notes yet',
              message:
                  'Open any topic and tap the notes icon (top right) to write '
                  'your own notes. They show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: valid.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Text(
                    '${valid.length} note${valid.length == 1 ? '' : 's'}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  );
                }
                final note = valid[i - 1];
                final topic = progress.topicById(note.topicId);
                final phase = progress.phaseById(
                  progress.phaseIdForTopic(note.topicId),
                );
                return FadeInUp(
                  duration: const Duration(milliseconds: 350),
                  from: 20,
                  child: Material(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => NoteEditorScreen.open(
                        context,
                        topicId: note.topicId,
                        topicTitle: topic.title,
                      ),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppTheme.warning.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.sticky_note_2_rounded,
                                color: AppTheme.warning,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Phase ${phase.id} • ${phase.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    topic.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    note.text.trim(),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textSecondary,
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Edited ${_ago(note.updatedAt)}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Open lesson',
                              onPressed: () =>
                                  TopicScreen.open(context, note.topicId),
                              icon: const Icon(
                                Icons.menu_book_rounded,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

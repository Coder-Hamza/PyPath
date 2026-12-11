import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/topic_tile.dart';
import 'topic_screen.dart';

/// Topics the learner saved to review later. Swipe to remove.
class BookmarksScreen extends StatelessWidget {
  static const String routeName = '/bookmarks';

  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ProgressService>();
    final notes = context.watch<NotesService>();
    final items = service.bookmarkedTopics;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: items.isEmpty
          ? const EmptyState(
              art: EmptyArt.bookmarks,
              title: 'No bookmarks yet',
              message: 'Tap the bookmark icon on any topic to save it here for quick review.',
            )
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Text(
                    '${items.length} saved topic${items.length == 1 ? '' : 's'} • swipe to remove',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  );
                }
                final item = items[i - 1];
                final index = item.phase.topics.indexWhere(
                  (t) => t.id == item.topic.id,
                );
                return Dismissible(
                  key: ValueKey(item.topic.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.error,
                    ),
                  ),
                  onDismissed: (_) {
                    final messenger = ScaffoldMessenger.of(context);
                    service.toggleBookmark(item.topic.id);
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('Removed "${item.topic.title}"'),
                          action: SnackBarAction(
                            label: 'UNDO',
                            textColor: AppTheme.accent,
                            onPressed: () =>
                                service.toggleBookmark(item.topic.id),
                          ),
                        ),
                      );
                  },
                  child: FadeInUp(
                    delay: Duration(milliseconds: 40 * (i - 1)),
                    duration: const Duration(milliseconds: 350),
                    from: 20,
                    child: TopicTile(
                      topic: item.topic,
                      index: index,
                      phaseLabel:
                          'Phase ${item.phase.id} • ${item.phase.title}',
                      isLocked: item.phase.isLocked,
                      isBookmarked: true,
                      hasNote: notes.hasNote(item.topic.id),
                      quizScore: service.quizScore(item.topic.id),
                      onTap: () => TopicScreen.open(context, item.topic.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

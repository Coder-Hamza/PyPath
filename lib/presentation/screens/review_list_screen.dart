import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/progress_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/empty_state.dart';
import '../widgets/topic_tile.dart';
import 'quiz_screen.dart';
import 'topic_screen.dart';

/// Topics marked "difficult" from the topic screen (flag button).
class ReviewListScreen extends StatelessWidget {
  static const String routeName = '/review-list';
  const ReviewListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final items = progress.difficultTopics;
    return Scaffold(
      appBar: AppBar(title: Text('Review list (${items.length})')),
      body: items.isEmpty
          ? const EmptyState(
              art: EmptyArt.bookmarks,
              title: 'Nothing to review',
              message:
                  'Tap the flag on a lesson you find difficult — it will '
                  'show up here so you can come back to it.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final item = items[i];
                return Dismissible(
                  key: ValueKey(item.topic.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconText.of(AppGlyph.done, 'Got it'),
                  ),
                  onDismissed: (_) => progress.toggleDifficult(item.topic.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TopicTile(
                        topic: item.topic,
                        index: item.phase.topics.indexWhere(
                          (t) => t.id == item.topic.id,
                        ),
                        phaseLabel:
                            'Phase ${item.phase.id} • ${item.phase.title}',
                        isLocked: item.phase.isLocked,
                        quizScore: progress.quizScore(item.topic.id),
                        onTap: () => TopicScreen.open(context, item.topic.id),
                      ),
                      if (item.topic.hasQuiz)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                settings: const RouteSettings(
                                  name: QuizScreen.routeName,
                                ),
                                builder: (_) =>
                                    QuizScreen(topicId: item.topic.id),
                              ),
                            ),
                            icon: const Icon(Icons.quiz_rounded, size: 18),
                            label: const Text('Practice quiz'),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

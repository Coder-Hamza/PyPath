import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/topic_tile.dart';
import 'chat_screen.dart';
import 'topic_screen.dart';

/// Search every topic in every phase by name.
class SearchScreen extends StatefulWidget {
  static const String routeName = '/search';

  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  static const _suggestions = [
    'Loops',
    'Functions',
    'JOIN',
    'Pandas',
    'Prompt',
    'RAG',
    'Agent',
    'Docker',
    'Interview',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _query = value);
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ProgressService>();
    final notes = context.watch<NotesService>();
    final results = service.searchTopics(_query);
    final textTheme = Theme.of(context).textTheme;
    final hasQuery = _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Search topics, e.g. "lists"',
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: AppTheme.textMuted,
              ),
              filled: true,
              fillColor: AppTheme.card,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.accent,
              ),
              suffixIcon: hasQuery
                  ? IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => _setQuery(''),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      body: !hasQuery
          ? _buildSuggestions(textTheme, service.totalTopics)
          : results.isEmpty
          ? _buildEmpty(textTheme)
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: results.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Text(
                    '${results.length} result${results.length == 1 ? '' : 's'}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  );
                }
                final hit = results[i - 1];
                final index = hit.phase.topics.indexWhere(
                  (t) => t.id == hit.topic.id,
                );
                return FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  from: 16,
                  child: TopicTile(
                    topic: hit.topic,
                    index: index,
                    phaseLabel: 'Phase ${hit.phase.id} • ${hit.phase.title}',
                    isLocked: hit.phase.isLocked,
                    isBookmarked: service.isBookmarked(hit.topic.id),
                    hasNote: notes.hasNote(hit.topic.id),
                    quizScore: service.quizScore(hit.topic.id),
                    onTap: () => TopicScreen.open(context, hit.topic.id),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSuggestions(TextTheme textTheme, int totalTopics) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          'Search $totalTopics topics across 10 phases',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          'Try one of these:',
          style: textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in _suggestions)
              ActionChip(
                label: Text(s),
                onPressed: () => _setQuery(s),
                backgroundColor: AppTheme.card,
                side: BorderSide(color: AppTheme.cardBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmpty(TextTheme textTheme) {
    return EmptyState(
      art: EmptyArt.search,
      title: 'No topics found for "$_query"',
      message: 'Try a shorter word, like "loop" or "sql". Or ask PyPath AI.',
      actionLabel: 'Ask PyPath AI',
      actionIcon: Icons.auto_awesome_rounded,
      onAction: () =>
          ChatScreen.open(context, initialMessage: 'Explain: $_query'),
    );
  }
}

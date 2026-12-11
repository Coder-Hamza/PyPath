import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/content/phases_data.dart';
import '../../domain/models/glossary_term.dart';
import '../../services/glossary_service.dart';
import '../../services/progress_service.dart';
import '../widgets/code_block.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import 'topic_screen.dart';

/// Python / AI glossary: search, bookmark, jump to the related topic.
class GlossaryScreen extends StatefulWidget {
  static const String routeName = '/glossary';
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final glossary = context.read<GlossaryService>();
    await Future.wait([
      glossary.init(),
      Future<void>.delayed(const Duration(milliseconds: 500)),
    ]);
    if (mounted) setState(() => _refreshing = false);
  }

  final _search = TextEditingController();
  String _query = '';
  bool _bookmarkedOnly = false;
  String? _expandedId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glossary = context.watch<GlossaryService>();
    final results = glossary.search(_query, bookmarkedOnly: _bookmarkedOnly);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Glossary'),
        actions: [
          IconButton(
            tooltip: _bookmarkedOnly
                ? 'Show all terms'
                : 'Show bookmarked terms',
            onPressed: () => setState(() => _bookmarkedOnly = !_bookmarkedOnly),
            icon: Badge(
              isLabelVisible: glossary.bookmarkCount > 0,
              label: Text('${glossary.bookmarkCount}'),
              backgroundColor: AppTheme.secondary,
              child: Icon(
                _bookmarkedOnly
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: _bookmarkedOnly ? AppTheme.secondary : null,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              key: const ValueKey('glossary-search'),
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText:
                    'Search ${glossary.terms.length} terms (e.g. RAG, dict, async)',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.accent,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: AppTheme.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 6),
            child: Row(
              children: [
                Text(
                  _bookmarkedOnly
                      ? '${results.length} bookmarked'
                      : '${results.length} term${results.length == 1 ? '' : 's'}',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: AppTheme.accent,
              child: _refreshing
                  ? const ListSkeleton()
                  : results.isEmpty
                  ? EmptyState(
                      art: _bookmarkedOnly
                          ? EmptyArt.bookmarks
                          : EmptyArt.search,
                      title: _bookmarkedOnly
                          ? 'No bookmarked terms'
                          : 'No terms found',
                      message: _bookmarkedOnly
                          ? 'Tap the bookmark on any term to save it here.'
                          : 'Try another word, like "list", "api" or "embedding".',
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final term = results[i];
                        return FadeInUp(
                          from: 14,
                          duration: const Duration(milliseconds: 280),
                          child: _TermCard(
                            term: term,
                            expanded:
                                _expandedId == term.id || results.length == 1,
                            bookmarked: glossary.isBookmarked(term.id),
                            onTap: () => setState(
                              () => _expandedId = _expandedId == term.id
                                  ? null
                                  : term.id,
                            ),
                            onBookmark: () => glossary.toggleBookmark(term.id),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  final GlossaryTerm term;
  final bool expanded;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const _TermCard({
    required this.term,
    required this.expanded,
    required this.bookmarked,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = context.read<ProgressService>();
    final phaseTitle = PhasesData.phases
        .firstWhere(
          (p) => p.id == term.phaseId,
          orElse: () => PhasesData.phases.first,
        )
        .title;
    final topicId = term.topicId;
    final hasTopic = topicId != null && progress.topicExists(topicId);
    final topicTitle = hasTopic ? progress.topicById(topicId).title : null;

    return Material(
      color: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: expanded
              ? AppTheme.accent.withValues(alpha: 0.5)
              : AppTheme.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 6, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          term.term,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Phase ${term.phaseId} • $phaseTitle',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark term',
                    onPressed: onBookmark,
                    icon: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: bookmarked
                          ? AppTheme.secondary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  term.definition,
                  maxLines: expanded ? null : 2,
                  overflow: expanded ? null : TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.bodyText,
                    height: 1.5,
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                alignment: Alignment.topCenter,
                child: !expanded
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 12, right: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Example',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppTheme.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (term.exampleIsCode)
                              CodeBlock(code: term.example, fontSize: 12)
                            else
                              Text(
                                term.example,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            if (hasTopic) ...[
                              const SizedBox(height: 10),
                              TextButton.icon(
                                onPressed: () =>
                                    TopicScreen.open(context, topicId),
                                icon: const Icon(
                                  Icons.menu_book_rounded,
                                  size: 18,
                                ),
                                label: Text('Open topic: $topicTitle'),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

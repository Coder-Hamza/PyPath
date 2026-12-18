import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/topic_model.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import '../widgets/code_block.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/motion.dart';
import '../widgets/study_time_tracker.dart';
import 'code_playground_screen.dart';
import 'note_editor_screen.dart';
import 'quiz_screen.dart';
import 'snippets_screen.dart';
import '../widgets/glass.dart';

/// A full lesson: concept → analogy → why → examples → mistakes → summary,
/// followed by the quiz button.
class TopicScreen extends StatefulWidget {
  static const String routeName = '/topic';

  final String topicId;

  const TopicScreen({super.key, required this.topicId});

  /// Opens a topic, refusing politely if its phase is still locked.
  /// Opens a topic in place of the current one (previous / next / swipe),
  /// sliding in from the right (forward) or the left.
  static void replaceWith(
    BuildContext context,
    String topicId, {
    required bool forward,
  }) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        settings: const RouteSettings(name: routeName),
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) =>
            GlassBackground(child: TopicScreen(topicId: topicId)),
        transitionsBuilder: (_, a, _, child) => SlideTransition(
          position: Tween(
            begin: Offset(forward ? 1 : -1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    );
  }

  /// Estimated reading time of the lesson text ("~3 min read").
  static int readMinutes(TopicModel topic) => estimateReadMinutes([
    topic.content,
    topic.analogy,
    topic.whyImportant,
    for (final e in topic.examples) e.description,
    for (final m in topic.mistakes) m.explanation,
    ...topic.summary,
  ]);

  /// Up to 3 other topics of the same phase (nearest first), skipping the
  /// previous and next topics, which have their own buttons.
  static List<TopicModel> relatedTopics(
    List<TopicModel> phaseTopics,
    String topicId,
  ) {
    final i = phaseTopics.indexWhere((t) => t.id == topicId);
    if (i < 0) return const [];
    final others =
        <TopicModel>[
          for (var j = 0; j < phaseTopics.length; j++)
            if ((j - i).abs() > 1) phaseTopics[j],
        ]..sort(
          (a, b) => (phaseTopics.indexOf(a) - i).abs().compareTo(
            (phaseTopics.indexOf(b) - i).abs(),
          ),
        );
    final related = others.take(3).toList();
    // Small phases: fall back to the neighbours.
    if (related.length < 2) {
      for (final j in [i + 1, i - 1]) {
        if (j >= 0 && j < phaseTopics.length && related.length < 2) {
          related.add(phaseTopics[j]);
        }
      }
    }
    return related;
  }

  static void open(BuildContext context, String topicId) {
    final service = context.read<ProgressService>();
    final phaseId = service.phaseIdForTopic(topicId);
    if (!service.isPhaseUnlocked(phaseId)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.lock_rounded,
                  color: AppTheme.warning,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Complete Phase ${phaseId - 1} to unlock this topic.',
                  ),
                ),
              ],
            ),
          ),
        );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => TopicScreen(topicId: topicId),
      ),
    );
  }

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen>
    with WidgetsBindingObserver, StudyTimeTracker<TopicScreen> {
  final _conceptKey = GlobalKey();
  final _codeKey = GlobalKey();
  final _mistakesKey = GlobalKey();
  final _summaryKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProgressService>().setLastTopic(widget.topicId);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleDifficult(ProgressService service) async {
    final marked = await service.toggleDifficult(widget.topicId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            marked
                ? 'Added to your review list (Home ⋮ → Review list)'
                : 'Removed from your review list.',
          ),
        ),
      );
  }

  void _goSibling(List<TopicModel> topics, int index, {required bool forward}) {
    final target = index + (forward ? 1 : -1);
    if (target < 0 || target >= topics.length) return;
    TopicScreen.replaceWith(context, topics[target].id, forward: forward);
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  Future<void> _toggleBookmark(ProgressService service) async {
    final nowBookmarked = await service.toggleBookmark(widget.topicId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            nowBookmarked
                ? 'Bookmarked — find it under Bookmarks on the home screen.'
                : 'Bookmark removed.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ProgressService>();
    if (!service.topicExists(widget.topicId)) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          title: 'Lesson not found',
          message:
              "We couldn't find this lesson. It may have moved in an update.",
          retryLabel: 'Go back',
          onRetry: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    final topic = service.topicById(widget.topicId);
    final phase = service.phaseById(service.phaseIdForTopic(widget.topicId));
    final topicIndex = phase.topics.indexWhere((t) => t.id == widget.topicId);
    final bestScore = service.quizScore(widget.topicId);
    final bookmarked = service.isBookmarked(widget.topicId);
    final hasNote = context.watch<NotesService>().hasNote(widget.topicId);
    final difficult = service.isDifficult(widget.topicId);
    final textTheme = Theme.of(context).textTheme;
    final topics = phase.topics;
    final prev = topicIndex > 0 ? topics[topicIndex - 1] : null;
    final next = topicIndex >= 0 && topicIndex < topics.length - 1
        ? topics[topicIndex + 1]
        : null;
    final related = TopicScreen.relatedTopics(topics, widget.topicId);

    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: _ReadingProgressBar(controller: _scroll),
        ),
        title: Text(
          phase.title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: hasNote ? 'Edit my notes' : 'Add notes',
            onPressed: () => NoteEditorScreen.open(
              context,
              topicId: widget.topicId,
              topicTitle: topic.title,
            ),
            icon: Badge(
              isLabelVisible: hasNote,
              smallSize: 8,
              backgroundColor: AppTheme.warning,
              child: Icon(
                hasNote ? Icons.sticky_note_2_rounded : Icons.edit_note_rounded,
                color: hasNote ? AppTheme.warning : AppTheme.textPrimary,
              ),
            ),
          ),
          IconButton(
            tooltip: difficult
                ? 'Remove from review list'
                : 'Mark as difficult',
            onPressed: () => _toggleDifficult(service),
            icon: Icon(
              difficult ? Icons.flag_rounded : Icons.outlined_flag_rounded,
              color: difficult ? AppTheme.error : AppTheme.textPrimary,
            ),
          ),
          IconButton(
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark this topic',
            onPressed: () => _toggleBookmark(service),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                key: ValueKey(bookmarked),
                color: bookmarked ? AppTheme.secondary : AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
      // Settings → Text size scales the lesson content.
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(
            MediaQuery.textScalerOf(context).scale(1) *
                context.watch<UserPrefsService>().textSize.scale,
          ),
        ),
        // Swipe left / right to move between topics of the phase.
        child: GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() < 450) return;
            _goSibling(topics, topicIndex, forward: v < 0);
          },
          child: SingleChildScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- Header ----------------
                FadeInDown(
                  duration: const Duration(milliseconds: 450),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Chip(
                        label:
                            'Phase ${phase.id} • Topic ${topicIndex + 1}/${phase.totalTopics}',
                        color: AppTheme.accent,
                      ),
                      DifficultyBadge(difficulty: topic.difficulty),
                      _Chip(
                        icon: Icons.menu_book_rounded,
                        label: '~${TopicScreen.readMinutes(topic)} min read',
                        color: AppTheme.textSecondary,
                      ),
                      if (difficult)
                        const _Chip(
                          icon: Icons.flag_rounded,
                          label: 'Review list',
                          color: AppTheme.error,
                        ),
                      if (topic.isCompleted)
                        const _Chip(
                          icon: Icons.check_circle_rounded,
                          label: 'Completed',
                          color: AppTheme.success,
                        ),
                      if (bestScore != null)
                        _Chip(
                          label: 'Best quiz: $bestScore%',
                          color: AppTheme.secondary,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    topic.title,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ---------------- Section shortcuts ----------------
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _JumpChip(
                        icon: Icons.lightbulb_rounded,
                        label: 'Concept',
                        onTap: () => _scrollTo(_conceptKey),
                      ),
                      if (topic.examples.isNotEmpty)
                        _JumpChip(
                          icon: Icons.code_rounded,
                          label: 'Code',
                          onTap: () => _scrollTo(_codeKey),
                        ),
                      if (topic.mistakes.isNotEmpty)
                        _JumpChip(
                          icon: Icons.bug_report_rounded,
                          label: 'Mistakes',
                          onTap: () => _scrollTo(_mistakesKey),
                        ),
                      if (topic.summary.isNotEmpty)
                        _JumpChip(
                          icon: Icons.checklist_rounded,
                          label: 'Summary',
                          onTap: () => _scrollTo(_summaryKey),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // ---------------- 1. Concept ----------------
                _SectionHeader(
                  key: _conceptKey,
                  icon: Icons.lightbulb_rounded,
                  title: 'Concept',
                ),
                FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  child: LessonText(content: topic.content),
                ),
                if (topic.analogy.isNotEmpty)
                  _InfoCard(
                    icon: Icons.emoji_objects_rounded,
                    title: 'Real-world analogy',
                    text: topic.analogy,
                    color: AppTheme.secondary,
                  ),
                if (topic.whyImportant.isNotEmpty)
                  _InfoCard(
                    icon: Icons.rocket_launch_rounded,
                    title: 'Why is this important?',
                    text: topic.whyImportant,
                    color: AppTheme.accent,
                  ),

                // ---------------- 2. Code examples ----------------
                if (topic.examples.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _SectionHeader(
                    key: _codeKey,
                    icon: Icons.code_rounded,
                    title: 'Code Examples',
                  ),
                  for (final example in topic.examples)
                    _ExampleView(
                      example: example,
                      topicTitle: topic.title,
                      topicId: topic.id,
                    ),
                ],

                // ---------------- 3. Common mistakes ----------------
                if (topic.mistakes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _SectionHeader(
                    key: _mistakesKey,
                    icon: Icons.bug_report_rounded,
                    title: 'Common Mistakes',
                    color: AppTheme.error,
                  ),
                  for (var i = 0; i < topic.mistakes.length; i++)
                    _MistakeView(
                      number: i + 1,
                      mistake: topic.mistakes[i],
                      topicTitle: topic.title,
                    ),
                ],

                // ---------------- 4. Summary ----------------
                if (topic.summary.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _SectionHeader(
                    key: _summaryKey,
                    icon: Icons.checklist_rounded,
                    title: 'Quick Summary',
                    color: AppTheme.success,
                  ),
                  _SummaryCard(points: topic.summary),
                ],

                // ---------------- Related & navigation ----------------
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _SectionHeader(
                    icon: Icons.hub_rounded,
                    title: 'Related topics',
                    color: AppTheme.secondary,
                  ),
                  for (final r in related)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Pressable(
                        child: Material(
                          color: AppTheme.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: AppTheme.cardBorder),
                          ),
                          child: ListTile(
                            key: ValueKey('related-${r.id}'),
                            leading: Icon(
                              r.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.article_outlined,
                              color: r.isCompleted
                                  ? AppTheme.success
                                  : AppTheme.secondary,
                            ),
                            title: Text(
                              r.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              'Topic ${topics.indexOf(r) + 1} • ~${r.estimatedMinutes} min',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => TopicScreen.replaceWith(
                              context,
                              r.id,
                              forward: topics.indexOf(r) > topicIndex,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: prev == null
                          ? const SizedBox()
                          : OutlinedButton(
                              key: const ValueKey('topic-prev'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              onPressed: () => _goSibling(
                                topics,
                                topicIndex,
                                forward: false,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.chevron_left_rounded),
                                  Flexible(
                                    child: Text(
                                      prev.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: next == null
                          ? const SizedBox()
                          : OutlinedButton(
                              key: const ValueKey('topic-next'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              onPressed: () =>
                                  _goSibling(topics, topicIndex, forward: true),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      next.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      'Tip: swipe left or right to change topic',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: _QuizButton(topic: topic),
      ),
    );
  }
}

// =============================================================================
// Sections
// =============================================================================

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.color = AppTheme.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeInUp(
      duration: const Duration(milliseconds: 450),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.bodyText,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleView extends StatelessWidget {
  final CodeExample example;
  final String topicTitle;
  final String topicId;
  const _ExampleView({
    required this.example,
    required this.topicTitle,
    required this.topicId,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeInUp(
      duration: const Duration(milliseconds: 450),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              example.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.accent,
              ),
            ),
            if (example.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                example.description,
                style: textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 10),
            CodeBlock(
              code: example.code,
              onSave: () => saveCodeAsSnippet(
                context,
                title: '$topicTitle — ${example.title}',
                code: example.code,
                topicId: topicId,
              ),
              onTryIt: () => CodePlaygroundScreen.open(
                context,
                title: example.title,
                code: example.code,
                topicTitle: topicTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MistakeView extends StatelessWidget {
  final int number;
  final CommonMistake mistake;
  final String topicTitle;

  const _MistakeView({
    required this.number,
    required this.mistake,
    required this.topicTitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeInUp(
      duration: const Duration(milliseconds: 450),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppTheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    mistake.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CodeBlock(
              code: mistake.wrongCode,
              variant: CodeBlockVariant.wrong,
              label: 'Wrong',
              showCopy: false,
              fontSize: 12.5,
            ),
            const SizedBox(height: 10),
            CodeBlock(
              code: mistake.correctCode,
              variant: CodeBlockVariant.correct,
              label: 'Correct',
              fontSize: 12.5,
              onTryIt: () => CodePlaygroundScreen.open(
                context,
                title: 'Fix: ${mistake.title}',
                code: mistake.correctCode,
                topicTitle: topicTitle,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.tips_and_updates_rounded,
                  color: AppTheme.warning,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mistake.explanation,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final List<String> points;
  const _SummaryCard({required this.points});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeInUp(
      duration: const Duration(milliseconds: 450),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.success.withValues(alpha: 0.10),
              AppTheme.accent.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.success.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            for (final point in points.take(5))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.success,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        point,
                        style: textTheme.bodyMedium?.copyWith(height: 1.5),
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

class _QuizButton extends StatelessWidget {
  final TopicModel topic;
  const _QuizButton({required this.topic});

  @override
  Widget build(BuildContext context) {
    if (!topic.hasQuiz) {
      // Topics without a quiz are completed by confirming they were read.
      return ElevatedButton.icon(
        onPressed: topic.isCompleted
            ? null
            : () async {
                await context.read<ProgressService>().markTopicCompleted(
                  topic.id,
                );
                if (context.mounted) showConfettiBurst(context);
              },
        icon: const Icon(Icons.check_circle_rounded),
        label: Text(topic.isCompleted ? 'Completed' : 'Mark as Completed'),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            settings: const RouteSettings(name: QuizScreen.routeName),
            builder: (_) => QuizScreen(topicId: topic.id),
          ),
        ),
        icon: const Icon(Icons.quiz_rounded),
        label: Text(
          topic.isCompleted
              ? 'Retake the Quiz (${topic.quiz.length} Qs)'
              : 'I\'ve read it — Take the Quiz',
        ),
      ),
    );
  }
}

/// Renders lesson text: paragraphs, "• " bullets and "1. " numbered steps.
class LessonText extends StatelessWidget {
  final String content;
  const LessonText({super.key, required this.content});

  static final RegExp _numbered = RegExp(r'^(\d+)\.\s+(.*)$');

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.bodyText, height: 1.65, fontSize: 15);

    final widgets = <Widget>[];
    final paragraphs = content.trim().split(RegExp(r'\n\s*\n'));

    for (final paragraph in paragraphs) {
      for (final rawLine in paragraph.split('\n')) {
        final line = rawLine.trim();
        if (line.isEmpty) continue;

        if (line.startsWith('• ') || line.startsWith('- ')) {
          widgets.add(
            _ListLine(
              marker: Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(top: 9),
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
              ),
              text: line.substring(2),
              style: body,
            ),
          );
        } else if (_numbered.hasMatch(line)) {
          final match = _numbered.firstMatch(line)!;
          widgets.add(
            _ListLine(
              marker: Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  match.group(1)!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              text: match.group(2)!,
              style: body,
            ),
          );
        } else {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(line, style: body),
            ),
          );
        }
      }
      widgets.add(const SizedBox(height: 10));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

class _ListLine extends StatelessWidget {
  final Widget marker;
  final String text;
  final TextStyle? style;

  const _ListLine({required this.marker, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Align(alignment: Alignment.topLeft, child: marker),
          ),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

class _JumpChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _JumpChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        onPressed: onTap,
        avatar: Icon(icon, size: 16, color: AppTheme.accent),
        label: Text(label),
        labelStyle: Theme.of(context).textTheme.labelMedium,
        backgroundColor: AppTheme.card,
        side: BorderSide(color: AppTheme.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Chip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Thin bar under the app bar showing how far the lesson has been read.
class _ReadingProgressBar extends StatelessWidget {
  final ScrollController controller;
  const _ReadingProgressBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        var value = 0.0;
        if (controller.hasClients && controller.position.hasContentDimensions) {
          final max = controller.position.maxScrollExtent;
          value = max <= 0 ? 1 : (controller.offset / max).clamp(0.0, 1.0);
        }
        return LinearProgressIndicator(
          key: const ValueKey('reading-progress'),
          value: value,
          minHeight: 3,
          backgroundColor: Colors.transparent,
          color: AppTheme.accent,
        );
      },
    );
  }
}

import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/content/phases_data.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/phase_model.dart';
import '../../services/certificate_service.dart';
import '../../services/greeting.dart';
import '../../services/notes_service.dart';
import '../../services/notification_service.dart';
import '../../services/progress_service.dart';
import '../../services/snippet_service.dart';
import '../../services/user_prefs_service.dart';
import '../../services/xp_service.dart';
import '../widgets/data_actions.dart';
import '../widgets/gamification_cards.dart';
import '../widgets/motion.dart';
import '../widgets/phase_card.dart';
import '../widgets/progress_dashboard.dart';
import '../widgets/pypath_logo.dart';
import '../widgets/reminder_sheet.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/smart_home.dart';
import '../widgets/streak_widgets.dart';
import 'bookmarks_screen.dart';
import 'certificates_screen.dart';
import 'chat_screen.dart';
import 'glossary_screen.dart';
import 'notes_screen.dart';
import 'phase_detail_screen.dart';
import 'progress_card_screen.dart';
import 'review_list_screen.dart';
import 'roadmap_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'snippets_screen.dart';

/// Home: greeting, quick actions, progress, difficulty filter, phases, quote.
class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _quote;
  bool _refreshing = false;

  /// Pull-to-refresh: re-reads saved progress and picks a new quote.
  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final progress = context.read<ProgressService>();
    try {
      await Future.wait([
        progress.reload(),
        // Keep the skeleton visible briefly so the refresh feels intentional.
        Future<void>.delayed(const Duration(milliseconds: 700)),
      ]);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not refresh. Please try again.')),
        );
      }
    }
    if (!mounted) return;
    final quotes = PhasesData.motivationalQuotes;
    setState(() {
      _refreshing = false;
      _quote = quotes[Random().nextInt(quotes.length)];
    });
  }

  @override
  void initState() {
    super.initState();
    final quotes = PhasesData.motivationalQuotes;
    _quote = quotes[Random().nextInt(quotes.length)];
  }

  void _openPhase(PhaseModel phase) {
    if (phase.isLocked) {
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
                    'Complete Phase ${phase.id - 1} to unlock "${phase.title}".',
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
        settings: const RouteSettings(name: PhaseDetailScreen.routeName),
        builder: (_) => PhaseDetailScreen(phaseId: phase.id),
      ),
    );
  }

  void _push(String name, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: name),
        builder: (_) => screen,
      ),
    );
  }

  Future<void> _confirmReset() => confirmResetProgress(context);

  bool _celebrating = false;

  /// New certificates and level-ups are celebrated when Home is on top
  /// (ModalRoute.of makes Home rebuild when a screen above it closes).
  void _scheduleCelebrations(BuildContext context) {
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    final xp = context.watch<XpService>();
    final certs = context.watch<CertificateService>();
    if (!isCurrent || _celebrating) return;
    if (xp.pendingLevelUp == null && !certs.hasFresh) return;
    _celebrating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        for (final cert in certs.takeFresh()) {
          if (!mounted) return;
          await showDialog<void>(
            context: this.context,
            builder: (ctx) => AlertDialog(
              title: const Text('🎓 Certificate earned!'),
              content: Text(
                'You completed Phase ${cert.phaseId}: ${cert.phaseTitle}. '
                'Your certificate is saved in the app — share it with the world!',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Later'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    CertificatesScreen.openCertificate(
                      this.context,
                      cert.phaseId,
                    );
                  },
                  child: const Text('View'),
                ),
              ],
            ),
          );
        }
        final level = xp.pendingLevelUp;
        if (level != null && mounted) {
          await xp.acknowledgeLevelUp();
          if (mounted) await showLevelUpDialog(this.context, level);
        }
      } finally {
        _celebrating = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final prefs = context.watch<UserPrefsService>();
    final snippetCount = context.watch<SnippetService>().count;
    if (!progress.isInitialized) {
      // Still loading saved progress: skeleton instead of a blank screen.
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: DashboardSkeleton(),
          ),
        ),
      );
    }
    _scheduleCelebrations(context);
    final filter = prefs.difficultyFilter;
    final allPhases = progress.phases;
    final phases = filter == null
        ? allPhases
        : allPhases.where((p) => p.difficulty == filter).toList();
    final streak = progress.currentStreak;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FadeInUp(
        delay: const Duration(milliseconds: 500),
        child: FloatingActionButton.extended(
          heroTag: 'ask-ai',
          onPressed: () => ChatScreen.open(context),
          backgroundColor: AppTheme.secondary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Ask AI'),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppTheme.accent,
          backgroundColor: AppTheme.surface,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // ---------------- Header ----------------
              SliverToBoxAdapter(
                child: FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
                    child: Row(
                      children: [
                        const PyPathLogo(size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Greeting.greet(
                                  DateTime.now(),
                                  prefs.displayName,
                                ),
                                key: const ValueKey('home-greeting'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Greeting.todayLine(
                                  progress.minutesToday,
                                  prefs.dailyGoalMinutes,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color:
                                      progress.minutesToday >=
                                          prefs.dailyGoalMinutes
                                      ? AppTheme.success
                                      : AppTheme.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Roadmap',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _push(
                            RoadmapScreen.routeName,
                            const RoadmapScreen(),
                          ),
                          icon: const Icon(Icons.map_rounded),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Search topics',
                          onPressed: () => _push(
                            SearchScreen.routeName,
                            const SearchScreen(),
                          ),
                          icon: const Icon(Icons.search_rounded),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Bookmarks',
                          onPressed: () => _push(
                            BookmarksScreen.routeName,
                            const BookmarksScreen(),
                          ),
                          icon: Badge(
                            isLabelVisible: progress.bookmarkCount > 0,
                            label: Text('${progress.bookmarkCount}'),
                            backgroundColor: AppTheme.secondary,
                            child: const Icon(Icons.bookmarks_outlined),
                          ),
                        ),
                        PopupMenuButton<_MenuAction>(
                          tooltip: 'More',
                          icon: const Icon(Icons.more_vert_rounded),
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          onSelected: (action) {
                            switch (action) {
                              case _MenuAction.roadmap:
                                _push(
                                  RoadmapScreen.routeName,
                                  const RoadmapScreen(),
                                );
                              case _MenuAction.reviewList:
                                _push(
                                  ReviewListScreen.routeName,
                                  const ReviewListScreen(),
                                );
                              case _MenuAction.certificates:
                                _push(
                                  CertificatesScreen.routeName,
                                  const CertificatesScreen(),
                                );
                              case _MenuAction.glossary:
                                _push(
                                  GlossaryScreen.routeName,
                                  const GlossaryScreen(),
                                );
                              case _MenuAction.export:
                                shareProgressReport(context);
                              case _MenuAction.notes:
                                _push(
                                  NotesScreen.routeName,
                                  const NotesScreen(),
                                );
                              case _MenuAction.settings:
                                _push(
                                  SettingsScreen.routeName,
                                  const SettingsScreen(),
                                );
                              case _MenuAction.reminder:
                                showReminderSheet(context);
                              case _MenuAction.reset:
                                _confirmReset();
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: _MenuAction.roadmap,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.map_rounded,
                                  color: AppTheme.accent,
                                ),
                                title: Text('Roadmap'),
                              ),
                            ),
                            PopupMenuItem(
                              value: _MenuAction.reviewList,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.flag_rounded,
                                  color: AppTheme.error,
                                ),
                                title: Text(
                                  'Review list (${progress.difficultCount})',
                                ),
                              ),
                            ),
                            const PopupMenuItem(
                              value: _MenuAction.certificates,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.workspace_premium_rounded,
                                  color: AppColors.gold,
                                ),
                                title: Text('Certificates'),
                              ),
                            ),
                            const PopupMenuItem(
                              value: _MenuAction.glossary,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.menu_book_outlined,
                                  color: AppTheme.accent,
                                ),
                                title: Text('Glossary'),
                              ),
                            ),
                            PopupMenuItem(
                              value: _MenuAction.notes,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.sticky_note_2_outlined,
                                  color: AppTheme.warning,
                                ),
                                title: const Text('My notes'),
                                subtitle: Text(
                                  '${context.read<NotesService>().count} saved',
                                ),
                              ),
                            ),
                            const PopupMenuItem(
                              value: _MenuAction.export,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.ios_share_rounded,
                                  color: AppTheme.success,
                                ),
                                title: Text('Export progress'),
                              ),
                            ),
                            const PopupMenuItem(
                              value: _MenuAction.settings,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.settings_outlined,
                                  color: AppTheme.textSecondary,
                                ),
                                title: Text('Settings'),
                                subtitle: Text('AI key, goals'),
                              ),
                            ),
                            PopupMenuItem(
                              value: _MenuAction.reminder,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.notifications_active_outlined,
                                  color: AppTheme.accent,
                                ),
                                title: const Text('Daily reminder'),
                                subtitle: Text(
                                  context.read<NotificationService>().enabled
                                      ? 'On • ${context.read<NotificationService>().timeLabel}'
                                      : 'Off',
                                ),
                              ),
                            ),
                            const PopupMenuItem(
                              value: _MenuAction.reset,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.restart_alt_rounded,
                                  color: AppTheme.error,
                                ),
                                title: Text('Reset progress'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------------- Streak motivation + quick actions ----------------
              SliverToBoxAdapter(
                child: FadeIn(
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const StreakChip(),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                Greeting.streakMessage(streak),
                                key: const ValueKey('home-streak-message'),
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickAction(
                                emoji: '📖',
                                label: 'Glossary',
                                onTap: () => _push(
                                  GlossaryScreen.routeName,
                                  const GlossaryScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickAction(
                                key: const ValueKey('quick-snippets'),
                                emoji: '📌',
                                label: 'Snippets · $snippetCount',
                                onTap: () => _push(
                                  SnippetsScreen.routeName,
                                  const SnippetsScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickAction(
                                emoji: '📝',
                                label: 'My Notes',
                                onTap: () => _push(
                                  NotesScreen.routeName,
                                  const NotesScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickAction(
                                emoji: '🪪',
                                label: 'Progress Card',
                                onTap: () => _push(
                                  ProgressCardScreen.routeName,
                                  const ProgressCardScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------------- Smart cards: what to do next ----------------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      const ChallengeBanner(),
                      if (StartHereCard.shouldShow(prefs, progress))
                        StartHereCard(
                          onStart: () => _openPhase(progress.phaseById(1)),
                        ),
                      const ContinueLearningCard(),
                      const LevelCard(),
                      const SizedBox(height: 12),
                      const DailyChallengeCard(),
                      const SizedBox(height: 12),
                      const RevisionCard(),
                      const SizedBox(height: 12),
                      const TipOfTheDayCard(),
                    ],
                  ),
                ),
              ),

              // ---------------- Overall progress ----------------
              SliverToBoxAdapter(
                child: FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _refreshing
                          ? const DashboardSkeleton()
                          : const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StreakBadge(
                                  padding: EdgeInsets.only(bottom: 10),
                                ),
                                ProgressDashboard(),
                              ],
                            ),
                    ),
                  ),
                ),
              ),

              // ---------------- Weekly chart ----------------
              SliverToBoxAdapter(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 150),
                  duration: const Duration(milliseconds: 600),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
                    child: WeeklyProgressCard(),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Learning Path',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Spacer(),
                      Text(
                        filter == null
                            ? '${phases.length} phases'
                            : '${phases.length} of ${allPhases.length} phases',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------------- Difficulty filter ----------------
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Row(
                    children: [
                      for (final d in <Difficulty?>[null, ...Difficulty.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('filter-${d?.name ?? 'all'}'),
                            label: Text(
                              d == null ? 'All' : '${d.emoji} ${d.label}',
                            ),
                            selected: filter == d,
                            onSelected: (_) => prefs.setDifficultyFilter(d),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ---------------- Phase cards ----------------
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: phases.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final phase = phases[index];
                    return FadeInUp(
                      delay: Duration(milliseconds: 80 * index),
                      duration: const Duration(milliseconds: 500),
                      from: 40,
                      child: Pressable(
                        child: PhaseCard(
                          phase: phase,
                          onTap: () => _openPhase(phase),
                          onLongPress: () => showPhasePreview(
                            context,
                            phase,
                            onOpen: () => _openPhase(phase),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ---------------- Motivational quote ----------------
              SliverToBoxAdapter(
                child: FadeIn(
                  delay: const Duration(milliseconds: 600),
                  child: Padding(
                    // Extra bottom space so the "Ask AI" button never hides it.
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 96),
                    child: _QuoteCard(quote: _quote),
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

class _QuickAction extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({
    super.key,
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(child: _quickBody(context));
  }

  Widget _quickBody(BuildContext context) {
    return Material(
      color: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppTheme.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _MenuAction {
  roadmap,
  reviewList,
  certificates,
  glossary,
  notes,
  export,
  settings,
  reminder,
  reset,
}

class _QuoteCard extends StatelessWidget {
  final String quote;
  const _QuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: AppTheme.secondary,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            quote,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Keep going 🚀',
            style: textTheme.labelMedium?.copyWith(
              color: AppTheme.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

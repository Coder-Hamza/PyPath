import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';
import '../../services/progress_service.dart';
import '../../services/report_service.dart';
import '../../services/revision_service.dart';
import '../../services/user_prefs_service.dart';
import '../../services/xp_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/code_block.dart';
import '../widgets/motion.dart';
import '../widgets/progress_bar.dart';
import '../widgets/study_time_tracker.dart';
import 'bookmarks_screen.dart';
import 'certificates_screen.dart';
import 'phase_detail_screen.dart';
import 'search_screen.dart';
import 'topic_screen.dart';

/// One-question-at-a-time quiz with instant feedback and a results screen.
///
/// Optional 30-second timer per question (time out = wrong answer) and
/// Challenge Mode (shuffled questions, no hints, timer always on). Both come
/// from Settings unless passed explicitly.
class QuizScreen extends StatefulWidget {
  static const String routeName = '/quiz';

  /// Seconds allowed per question when the timer is on.
  static const int secondsPerQuestion = 30;

  final String topicId;

  /// Overrides Settings → "Quiz timer" when not null.
  final bool? timerEnabled;

  /// Overrides Settings → "Challenge mode" when not null.
  final bool? challengeMode;

  /// Random source for shuffling (tests pass a seeded one).
  final Random? random;

  /// Opened from "Due for Revision" (shows a revision badge).
  final bool revision;

  const QuizScreen({
    super.key,
    required this.topicId,
    this.timerEnabled,
    this.challengeMode,
    this.random,
    this.revision = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

/// What the learner answered for one question (for the wrong-answer review).
class _Answer {
  final QuizModel question;

  /// Chosen option index, or null when time ran out.
  final int? selected;
  const _Answer(this.question, this.selected);

  bool get timedOut => selected == null;
  bool get correct => selected != null && question.isCorrect(selected!);
}

class _QuizScreenState extends State<QuizScreen>
    with
        WidgetsBindingObserver,
        StudyTimeTracker<QuizScreen>,
        TickerProviderStateMixin {
  /// Marks "time ran out" in [_selected].
  static const int _timedOutIndex = -1;

  late final TopicModel _topic;
  late final bool _challenge;
  late final bool _timerOn;
  late final Random _random;
  late List<QuizModel> _questions;
  late final AnimationController _timer =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: QuizScreen.secondsPerQuestion),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _timeUp();
      });

  int _current = 0;
  int? _selected;
  int _correct = 0;
  int _hintsUsed = 0;
  bool _hintShown = false;
  bool _submitting = false;
  final List<_Answer> _answers = [];
  QuizSubmissionResult? _result;

  /// XP gained by this attempt and whether it counted as a revision.
  int _xpGained = 0;
  bool _revisionCounted = false;

  /// Time taken and the previous attempt's score (for the summary).
  final Stopwatch _watch = Stopwatch();
  Duration _timeTaken = Duration.zero;
  int? _previousPercent;
  bool _haptics = true;

  QuizModel get _question => _questions[_current];
  bool get _answered => _selected != null;
  bool get _timedOut => _selected == _timedOutIndex;
  bool get _isLast => _current == _questions.length - 1;
  bool get _hintsAllowed => !_challenge;

  @override
  void initState() {
    super.initState();
    _topic = context.read<ProgressService>().topicById(widget.topicId);
    UserPrefsService? prefs;
    try {
      prefs = context.read<UserPrefsService>();
    } catch (_) {
      prefs = null; // Settings not provided (e.g. isolated tests).
    }
    _challenge = widget.challengeMode ?? prefs?.challengeMode ?? false;
    _timerOn =
        _challenge || (widget.timerEnabled ?? prefs?.quizTimerOn ?? true);
    _random = widget.random ?? Random();
    _questions = _orderedQuestions();
    _haptics = prefs?.hapticsEnabled ?? true;
    _watch.start();
    _startTimer();
  }

  /// Vibration feedback: a light tap for right, a double "buzz" for wrong.
  void _feedback(bool correct) {
    if (!_haptics) return;
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
      Future<void>.delayed(
        const Duration(milliseconds: 120),
        HapticFeedback.heavyImpact,
      );
    }
  }

  Future<void> _report() async {
    final reports = context.read<ReportService?>();
    if (reports == null) return;
    final q = _question;
    final result = await showDialog<(ReportReason, String)>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );
    if (result == null || !mounted) return;
    await reports.add(
      topicId: _topic.id,
      question: q.question,
      reason: result.$1,
      note: result.$2,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Thanks! Report saved — see Settings → Reported problems.',
          ),
        ),
      );
  }

  Future<void> _shareResult() async {
    final r = _result;
    if (r == null) return;
    final text =
        'I scored ${r.scorePercent}% ($_correct/${_questions.length}) on the '
        '"${_topic.title}" quiz in ${_formatDuration(_timeTaken)} on PyPath 🐍'
        '${_xpGained > 0 ? ' and earned +$_xpGained XP' : ''}! #PyPath #Python';
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: 'My PyPath quiz result'),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sharing is not available here.')),
        );
      }
    }
  }

  static String _formatDuration(Duration d) {
    final m = d.inMinutes, s = d.inSeconds % 60;
    return m == 0 ? '${s}s' : '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  List<QuizModel> _orderedQuestions() {
    final list = List.of(_topic.quiz);
    if (_challenge) list.shuffle(_random);
    return list;
  }

  void _startTimer() {
    if (!_timerOn || _questions.isEmpty) return;
    _timer.forward(from: 0);
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  /// Time ran out: counts as a wrong answer.
  void _timeUp() {
    if (_answered || !mounted || _result != null) return;
    _feedback(false);
    setState(() {
      _selected = _timedOutIndex;
      _answers.add(_Answer(_question, null));
    });
  }

  void _select(int index) {
    if (_answered) return;
    _timer.stop();
    _feedback(_question.isCorrect(index));
    setState(() {
      _selected = index;
      _answers.add(_Answer(_question, index));
      if (_question.isCorrect(index)) _correct++;
    });
  }

  void _showHint() {
    if (!_hintsAllowed || _hintShown || _answered) return;
    setState(() {
      _hintShown = true;
      _hintsUsed++;
    });
  }

  Future<void> _next() async {
    if (!_answered) return;
    if (!_isLast) {
      setState(() {
        _current++;
        _selected = null;
        _hintShown = false;
      });
      _startTimer();
      return;
    }
    setState(() => _submitting = true);
    final service = context.read<ProgressService>();
    // Optional services (not provided in some tests).
    final xp = context.read<XpService?>();
    final revisions = context.read<RevisionService?>();
    final xpBefore = xp?.totalXp ?? 0;
    final history = service.quizHistory(_topic.id);
    final previous = history.isEmpty ? null : history.first.percent;
    _watch.stop();
    final result = await service.submitQuiz(
      topicId: _topic.id,
      correctAnswers: _correct,
      totalQuestions: _questions.length,
      challenge: _challenge,
    );
    final revised =
        await revisions?.recordQuiz(_topic.id, result.scorePercent) ?? false;
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _result = result;
      _xpGained = (xp?.totalXp ?? 0) - xpBefore;
      _revisionCounted = revised;
      _timeTaken = _watch.elapsed;
      _previousPercent = previous;
    });

    // First time this topic is completed: a small confetti burst (a whole
    // phase gets the big celebration below instead).
    if (result.topicNewlyCompleted && !result.phaseNewlyCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showConfettiBurst(context);
      });
    }

    if (result.phaseNewlyCompleted) {
      final phase = service.phaseById(service.phaseIdForTopic(_topic.id));
      final unlockedId = result.unlockedPhaseId;
      // Let the results view build first, then celebrate on top of it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showPhaseCelebration(
          context,
          phaseId: phase.id,
          phaseTitle: phase.title,
          unlockedPhaseId: unlockedId,
          unlockedPhaseTitle: unlockedId != null
              ? service.phaseById(unlockedId).title
              : null,
        );
      });
    }
  }

  String _revisionLabel() {
    final entry = context.read<RevisionService?>()?.entryFor(_topic.id);
    if (entry == null) return 'Revision done';
    if (entry.mastered) return 'Revision done — topic mastered!';
    final days = entry.due!.difference(DateTime.now()).inHours / 24;
    final n = days.ceil().clamp(1, 99);
    return 'Revision done — next in $n day${n == 1 ? '' : 's'}';
  }

  void _retry() {
    setState(() {
      _current = 0;
      _selected = null;
      _correct = 0;
      _hintsUsed = 0;
      _hintShown = false;
      _answers.clear();
      _questions = _orderedQuestions();
      _result = null;
    });
    _watch
      ..reset()
      ..start();
    _startTimer();
  }

  /// Routes the quiz can return to: the phase's topic list, or the
  /// search / bookmarks list the learner came from (or home as a fallback).
  static bool _isListRoute(Route<dynamic> route) {
    const names = {
      PhaseDetailScreen.routeName,
      SearchScreen.routeName,
      BookmarksScreen.routeName,
    };
    return names.contains(route.settings.name) || route.isFirst;
  }

  void _backToPhase() {
    Navigator.of(context).popUntil(_isListRoute);
  }

  void _goToTopic(String topicId) {
    final navigator = Navigator.of(context);
    navigator.popUntil(_isListRoute);
    navigator.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: TopicScreen.routeName),
        builder: (_) => TopicScreen(topicId: topicId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${_challenge ? 'Challenge' : 'Quiz'}: ${_topic.title}',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: _questions.isEmpty
            ? _buildEmpty(context)
            : (_result == null
                  ? _buildQuestion(context)
                  : _buildResult(context)),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.quiz_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text('This topic has no quiz questions.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go back'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Question view
  // ---------------------------------------------------------------------------

  Widget _buildQuestion(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final q = _question;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${_current + 1} of ${_questions.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    'Score: $_correct',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GradientProgressBar(
                value: (_current + (_answered ? 1 : 0)) / _questions.length,
                height: 8,
                duration: const Duration(milliseconds: 400),
              ),
              if (_timerOn) ...[
                const SizedBox(height: 10),
                _TimerBar(controller: _timer, frozen: _answered),
              ],
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final incoming = child.key == ValueKey(_current);
              return SlideTransition(
                position: Tween(
                  begin: Offset(incoming ? 1 : -1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: ListView(
              key: ValueKey(_current),
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              children: [
                Row(
                  children: [
                    _TypeBadge(type: q.type),
                    if (widget.revision) ...[
                      const SizedBox(width: 8),
                      const _RevisionBadge(),
                    ],
                    if (_challenge) ...[
                      const SizedBox(width: 8),
                      const _ChallengeBadge(),
                    ],
                    const Spacer(),
                    if (context.read<ReportService?>() != null)
                      IconButton(
                        key: const ValueKey('report-problem'),
                        tooltip: 'Report a problem',
                        onPressed: _report,
                        visualDensity: VisualDensity.compact,
                        color: AppTheme.textMuted,
                        icon: const Icon(Icons.outlined_flag_rounded, size: 20),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                FadeInRight(
                  duration: const Duration(milliseconds: 400),
                  from: 40,
                  child: Text(
                    q.question,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
                if (q.hasCode) ...[
                  const SizedBox(height: 14),
                  FadeIn(
                    duration: const Duration(milliseconds: 400),
                    child: CodeBlock(
                      code: q.code,
                      showCopy: false,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                if (_hintsAllowed && q.hasHint && !_answered) ...[
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _hintShown
                        ? _HintCard(key: const ValueKey('hint'), hint: q.hint)
                        : Align(
                            key: const ValueKey('hint-button'),
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _showHint,
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.warning,
                              ),
                              icon: const Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Show hint'),
                            ),
                          ),
                  ),
                ],
                const SizedBox(height: 20),
                for (var i = 0; i < q.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeInUp(
                      delay: Duration(milliseconds: 70 * i),
                      duration: const Duration(milliseconds: 380),
                      from: 24,
                      child: _animatedOption(
                        _optionState(i),
                        _OptionTile(
                          label: String.fromCharCode(65 + i),
                          text: q.options[i],
                          state: _optionState(i),
                          onTap: () => _select(i),
                        ),
                      ),
                    ),
                  ),
                if (_answered)
                  FadeInUp(
                    duration: const Duration(milliseconds: 400),
                    child: _ExplanationCard(
                      correct: !_timedOut && q.isCorrect(_selected!),
                      timedOut: _timedOut,
                      correctAnswer: q.correctAnswer,
                      explanation: q.explanation,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              disabledBackgroundColor: AppTheme.cardBorder,
              disabledForegroundColor: AppTheme.textMuted,
            ),
            onPressed: _answered && !_submitting ? _next : null,
            child: _submitting
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppTheme.background,
                    ),
                  )
                : Text(_isLast ? 'See Results' : 'Next Question'),
          ),
        ),
      ],
    );
  }

  /// Wrong pick shakes; the right answer pulses when you missed it.
  Widget _animatedOption(_OptionState state, Widget tile) {
    final missed = _answered && (_timedOut || !_question.isCorrect(_selected!));
    if (state == _OptionState.wrong) {
      return ShakeX(duration: const Duration(milliseconds: 500), child: tile);
    }
    if (state == _OptionState.correct && missed) {
      return Pulse(delay: const Duration(milliseconds: 250), child: tile);
    }
    return tile;
  }

  _OptionState _optionState(int index) {
    if (!_answered) return _OptionState.idle;
    if (index == _question.correctAnswerIndex) return _OptionState.correct;
    if (index == _selected) return _OptionState.wrong;
    return _OptionState.dimmed;
  }

  // ---------------------------------------------------------------------------
  // Result view
  // ---------------------------------------------------------------------------

  Widget _buildResult(BuildContext context) {
    final result = _result!;
    final textTheme = Theme.of(context).textTheme;
    final service = context.read<ProgressService>();
    final passed = result.passed;
    final color = passed ? AppTheme.success : AppTheme.error;

    // Find the next topic in the same phase, if any.
    final phase = service.phaseById(service.phaseIdForTopic(_topic.id));
    final idx = phase.topics.indexWhere((t) => t.id == _topic.id);
    final nextTopic = idx >= 0 && idx < phase.topics.length - 1
        ? phase.topics[idx + 1]
        : null;

    String? unlockedTitle;
    if (result.unlockedPhaseId != null) {
      unlockedTitle = service.phaseById(result.unlockedPhaseId!).title;
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      children: [
        ZoomIn(
          duration: const Duration(milliseconds: 600),
          child: Center(
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.12),
                border: Border.all(color: color, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${result.scorePercent}%',
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  Text(
                    '$_correct / ${_questions.length} correct'
                    '${_hintsUsed > 0 ? '\n$_hintsUsed hint${_hintsUsed == 1 ? '' : 's'} used' : ''}',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (_challenge)
                    IconText.of(
                      AppGlyph.challenge,
                      'Challenge',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        FadeInUp(
          duration: const Duration(milliseconds: 500),
          child: Center(
            child: IconText.of(
              passed ? AppGlyph.celebrate : AppGlyph.strong,
              passed ? 'Great job!' : 'Almost there!',
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          duration: const Duration(milliseconds: 500),
          child: Text(
            passed
                ? (result.topicNewlyCompleted
                      ? '"${_topic.title}" is now complete.'
                      : 'You passed again. Your best score is saved.')
                : 'You need ${ProgressService.passPercent}% to complete this topic. '
                      'Review the lesson and try again.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        if (result.phaseNewlyCompleted) ...[
          const SizedBox(height: 24),
          BounceInUp(
            duration: const Duration(milliseconds: 800),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Phase ${phase.id} complete!',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          unlockedTitle != null
                              ? 'Unlocked Phase ${result.unlockedPhaseId}: $unlockedTitle'
                              : 'You finished the whole PyPath journey!',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SummaryStats(
          time: _formatDuration(_timeTaken),
          percent: result.scorePercent,
          previousPercent: _previousPercent,
        ),
        if (_xpGained > 0)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Center(
              child: ZoomIn(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  key: const ValueKey('quiz-xp-gained'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.secondary.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      CountUpText(
                        _xpGained,
                        prefix: '+',
                        suffix: ' XP',
                        duration: const Duration(milliseconds: 1200),
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_revisionCounted) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_revisionCounted)
                Chip(
                  key: const ValueKey('quiz-revision-done'),
                  avatar: Icon(
                    AppGlyph.revision.icon,
                    size: 18,
                    color: AppGlyph.revision.color,
                  ),
                  label: Text(_revisionLabel()),
                ),
            ],
          ),
        ],
        if (result.phaseNewlyCompleted) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => CertificatesScreen.openCertificate(
              context,
              service.phaseIdForTopic(_topic.id),
            ),
            icon: Icon(
              AppGlyph.certificate.icon,
              color: AppGlyph.certificate.color,
            ),
            label: const Text('View your certificate'),
          ),
        ],
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            key: const ValueKey('quiz-share'),
            onPressed: _shareResult,
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Share result'),
          ),
        ),
        const SizedBox(height: 20),
        ..._buildReview(context),
        if (passed && nextTopic != null)
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => _goToTopic(nextTopic.id),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text('Next: ${nextTopic.title}'),
            ),
          ),
        if (!passed)
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _retry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 260),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: passed
                ? _backToPhase
                : () => Navigator.of(context).pop(),
            icon: Icon(
              passed ? Icons.list_alt_rounded : Icons.menu_book_rounded,
            ),
            label: Text(passed ? 'Back to Topics' : 'Review the Lesson'),
          ),
        ),
      ],
    );
  }
}

extension on _QuizScreenState {
  /// Wrong-answer review + last attempts, shown on the results view.
  List<Widget> _buildReview(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final wrong = _answers.where((a) => !a.correct).toList();
    final history = context.read<ProgressService>().quizHistory(_topic.id);

    return [
      if (wrong.isNotEmpty) ...[
        Row(
          children: [
            const Icon(
              Icons.fact_check_rounded,
              color: AppTheme.warning,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Review: ${wrong.length} wrong answer${wrong.length == 1 ? '' : 's'}',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final a in wrong) _WrongAnswerCard(answer: a),
        const SizedBox(height: 12),
      ] else ...[
        Center(
          child: IconText.of(
            AppGlyph.sparkle,
            'Perfect — no wrong answers to review',
            style: textTheme.bodyMedium?.copyWith(color: AppTheme.success),
          ),
        ),
        const SizedBox(height: 20),
      ],
      if (history.isNotEmpty) ...[
        Text(
          'Last ${history.length} attempt${history.length == 1 ? '' : 's'}',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final h in history)
              Chip(
                avatar: Icon(
                  h.challenge ? Icons.bolt_rounded : Icons.history_rounded,
                  size: 16,
                  color: h.percent >= ProgressService.passPercent
                      ? AppTheme.success
                      : AppTheme.error,
                ),
                label: Text('${h.percent}% • ${h.date.day}/${h.date.month}'),
              ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    ];
  }
}

/// Animated 30-second countdown bar (green → amber → red).
class _TimerBar extends StatelessWidget {
  final AnimationController controller;

  /// Stop showing urgency once the question is answered.
  final bool frozen;
  const _TimerBar({required this.controller, required this.frozen});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final left = 1 - controller.value;
        final seconds = (left * QuizScreen.secondsPerQuestion).ceil();
        final color = left > 0.5
            ? AppTheme.success
            : (left > 0.2 ? AppTheme.warning : AppTheme.error);
        return Row(
          children: [
            Icon(
              Icons.timer_outlined,
              size: 16,
              color: frozen ? AppTheme.textMuted : color,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  key: const ValueKey('quiz-timer-bar'),
                  value: left,
                  minHeight: 6,
                  backgroundColor: AppTheme.cardBorder,
                  color: frozen ? AppTheme.textMuted : color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 32,
              child: Text(
                '${seconds}s',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: frozen ? AppTheme.textMuted : color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RevisionBadge extends StatelessWidget {
  const _RevisionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconText(
        Icons.auto_stories_rounded,
        'REVISION',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppTheme.accent, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ChallengeBadge extends StatelessWidget {
  const _ChallengeBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.flameOrange, AppColors.flameRed],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconText(
        Icons.bolt_rounded,
        'CHALLENGE',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _WrongAnswerCard extends StatelessWidget {
  final _Answer answer;
  const _WrongAnswerCard({required this.answer});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final q = answer.question;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.question,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (q.hasCode) ...[
            const SizedBox(height: 8),
            CodeBlock(code: q.code, showCopy: false, fontSize: 11.5),
          ],
          const SizedBox(height: 10),
          _ReviewLine(
            icon: Icons.close_rounded,
            color: AppTheme.error,
            label: 'Your answer',
            text: answer.timedOut
                ? "Time's up (no answer)"
                : q.options[answer.selected!],
          ),
          const SizedBox(height: 6),
          _ReviewLine(
            icon: Icons.check_rounded,
            color: AppTheme.success,
            label: 'Correct',
            text: q.correctAnswer,
          ),
          const SizedBox(height: 8),
          Text(
            q.explanation,
            style: textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String text;
  const _ReviewLine({
    required this.icon,
    required this.color,
    required this.label,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
                TextSpan(text: text),
              ],
            ),
            style: textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    Color border;
    Color fill;
    Color badge;
    IconData? trailing;
    switch (state) {
      case _OptionState.idle:
        border = AppTheme.cardBorder;
        fill = AppTheme.card;
        badge = AppTheme.accent;
        trailing = null;
      case _OptionState.correct:
        border = AppTheme.success;
        fill = AppTheme.success.withValues(alpha: 0.12);
        badge = AppTheme.success;
        trailing = Icons.check_circle_rounded;
      case _OptionState.wrong:
        border = AppTheme.error;
        fill = AppTheme.error.withValues(alpha: 0.12);
        badge = AppTheme.error;
        trailing = Icons.cancel_rounded;
      case _OptionState.dimmed:
        border = AppTheme.cardBorder;
        fill = AppTheme.card.withValues(alpha: 0.5);
        badge = AppTheme.textMuted;
        trailing = null;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: state == _OptionState.idle ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badge.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: badge,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(
                    color: state == _OptionState.dimmed
                        ? AppTheme.textMuted
                        : AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Icon(trailing, color: border),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final QuizType type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final practical = type == QuizType.practical;
    final color = practical ? AppTheme.secondary : AppTheme.accent;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              practical ? Icons.terminal_rounded : Icons.psychology_rounded,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              practical ? 'PRACTICAL' : 'CONCEPT',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  final String hint;
  const _HintCard({super.key, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warning.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_rounded,
            color: AppTheme.warning,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppTheme.textPrimary, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  final bool correct;
  final bool timedOut;
  final String correctAnswer;
  final String explanation;

  const _ExplanationCard({
    required this.correct,
    required this.explanation,
    this.timedOut = false,
    this.correctAnswer = '',
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = correct
        ? AppTheme.success
        : (timedOut ? AppTheme.error : AppTheme.warning);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct
                    ? Icons.lightbulb_rounded
                    : (timedOut ? Icons.timer_off_rounded : Icons.info_rounded),
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : (timedOut ? "Time's up!" : 'Not quite'),
                style: textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (timedOut && correctAnswer.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Correct answer: $correctAnswer',
              style: textTheme.bodyMedium?.copyWith(
                color: AppTheme.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            explanation,
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Time taken + comparison with the previous attempt.
class _SummaryStats extends StatelessWidget {
  final String time;
  final int percent;
  final int? previousPercent;
  const _SummaryStats({
    required this.time,
    required this.percent,
    this.previousPercent,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final prev = previousPercent;
    final diff = prev == null ? null : percent - prev;
    final compare = diff == null
        ? 'First attempt'
        : diff > 0
        ? '+$diff% vs last ($prev%)'
        : diff < 0
        ? '$diff% vs last ($prev%)'
        : 'Same as last ($prev%)';
    final compareIcon = diff == null
        ? Icons.flag_rounded
        : diff > 0
        ? AppGlyph.up.icon
        : diff < 0
        ? AppGlyph.down.icon
        : AppGlyph.same.icon;
    final compareColor = diff == null || diff == 0
        ? AppTheme.textSecondary
        : diff > 0
        ? AppTheme.success
        : AppTheme.warning;
    Widget tile(
      String label,
      IconData icon,
      String value,
      Color color,
      Key key,
    ) => Expanded(
      child: Container(
        key: key,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 2),
            IconText(
              icon,
              value,
              textAlign: TextAlign.center,
              style: t.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        tile(
          'Time taken',
          Icons.timer_rounded,
          time,
          AppTheme.accent,
          const ValueKey('quiz-time'),
        ),
        const SizedBox(width: 10),
        tile(
          'Last attempt',
          compareIcon,
          compare,
          compareColor,
          const ValueKey('quiz-compare'),
        ),
      ],
    );
  }
}

/// "Report a problem": reason + optional note.
class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  ReportReason _reason = ReportReason.wrongAnswer;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report a problem'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (v) => setState(() => _reason = v ?? _reason),
              child: Column(
                children: [
                  for (final r in ReportReason.values)
                    RadioListTile<ReportReason>(
                      value: r,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.label),
                    ),
                ],
              ),
            ),
            TextField(
              key: const ValueKey('report-note'),
              controller: _note,
              maxLines: 3,
              maxLength: ReportService.maxNoteLength,
              decoration: const InputDecoration(hintText: 'Details (optional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('report-send'),
          onPressed: () => Navigator.pop(context, (_reason, _note.text)),
          child: const Text('Save report'),
        ),
      ],
    );
  }
}

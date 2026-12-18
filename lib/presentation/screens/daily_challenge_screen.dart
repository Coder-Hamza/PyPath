import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/day.dart';
import '../../domain/models/daily_challenge.dart';
import '../../services/daily_challenge_service.dart';
import '../../services/progress_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/code_block.dart';

/// Today's challenge: quiz, code reading, concept recall or bug fix.
class DailyChallengeScreen extends StatefulWidget {
  static const String routeName = '/daily-challenge';
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  ChallengeRecord? _justFinished;

  Future<void> _finish(int correct, int total) async {
    final service = context.read<DailyChallengeService>();
    final record = await service.complete(correct: correct, total: total);
    if (!mounted) return;
    await context.read<ProgressService>().recordStudyActivity();
    setState(() => _justFinished = record);
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<DailyChallengeService>();
    final challenge = service.today;
    final record = _justFinished ?? service.todayRecord;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Challenge')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              GlyphBadge(
                icon: challenge.type.icon,
                color: challenge.type.color,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.type.label,
                      style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      challenge.type.description,
                      style: t.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (record != null)
            _ResultCard(
              record: record,
              streak: service.streak,
              fresh: _justFinished != null,
            )
          else if (challenge.type == ChallengeType.conceptRecall &&
              challenge.term != null)
            _ConceptRecall(challenge: challenge, onDone: _finish)
          else
            _QuestionFlow(
              key: ValueKey(challenge.dayKey),
              questions: challenge.questions,
              onDone: _finish,
            ),
          const SizedBox(height: 24),
          Text(
            'Last 7 days',
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ChallengeHistoryStrip(days: service.lastSevenDays),
          const SizedBox(height: 14),
          Text(
            '+${DailyChallengeService.xpPerChallenge} XP per challenge • '
            '+${DailyChallengeService.streakBonusXp} XP bonus for '
            '${DailyChallengeService.streakBonusEvery} days in a row • '
            'A new challenge appears every day at midnight.',
            style: t.labelSmall?.copyWith(
              color: AppTheme.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven circles (oldest → today): the challenge type's icon when done, a dash when missed.
class ChallengeHistoryStrip extends StatelessWidget {
  final List<ChallengeDay> days;
  final bool compact;
  const ChallengeHistoryStrip({
    super.key,
    required this.days,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final size = compact ? 26.0 : 36.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (i, d) in days.indexed)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: d.done
                    ? '${d.record!.type.label}: done (+${d.record!.xp} XP)'
                    : i == days.length - 1
                    ? 'Today'
                    : 'Missed',
                child: Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: d.done
                        ? AppTheme.success.withValues(alpha: 0.18)
                        : AppTheme.surface,
                    border: Border.all(
                      color: d.done
                          ? AppTheme.success
                          : i == days.length - 1
                          ? AppTheme.accent
                          : AppTheme.cardBorder,
                      width: i == days.length - 1 ? 1.8 : 1,
                    ),
                  ),
                  child: d.done
                      ? Icon(
                          d.record!.type.icon,
                          size: compact ? 12 : 16,
                          color: d.record!.type.color,
                        )
                      : Icon(
                          Icons.remove_rounded,
                          size: compact ? 12 : 16,
                          color: AppTheme.textMuted,
                        ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 4),
                Text(
                  i == days.length - 1 ? 'Today' : Day.weekday(d.day),
                  style: t.labelSmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ChallengeRecord record;
  final int streak;
  final bool fresh;
  const _ResultCard({
    required this.record,
    required this.streak,
    required this.fresh,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scored =
        record.type != ChallengeType.conceptRecall && record.total > 0;
    return Container(
      key: const ValueKey('challenge-result'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppTheme.success.withValues(alpha: 0.18),
            AppTheme.accent.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(color: AppTheme.success.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          GlyphBadge.of(AppGlyph.celebrate, size: 60, circle: true),
          const SizedBox(height: 6),
          Text(
            fresh ? 'Challenge complete!' : "Today's challenge is done",
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (scored)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${record.correct}/${record.total} correct',
                style: t.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            '+${record.xp} XP',
            style: t.headlineSmall?.copyWith(
              color: AppTheme.success,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (record.bonus)
            IconText.of(
              AppGlyph.streak,
              'Includes a +${DailyChallengeService.streakBonusXp} XP 7-day streak bonus',
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(color: AppTheme.warning),
            ),
          const SizedBox(height: 8),
          IconText.of(
            AppGlyph.streak,
            'Challenge streak: $streak day${streak == 1 ? '' : 's'}',
            style: t.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Come back tomorrow for a new one!',
            style: t.labelSmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Multiple-choice questions one after another (quiz / code reading / bug fix).
class _QuestionFlow extends StatefulWidget {
  final List<ChallengeQuestion> questions;
  final Future<void> Function(int correct, int total) onDone;
  const _QuestionFlow({
    super.key,
    required this.questions,
    required this.onDone,
  });

  @override
  State<_QuestionFlow> createState() => _QuestionFlowState();
}

class _QuestionFlowState extends State<_QuestionFlow> {
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _finishing = false;

  ChallengeQuestion get _q => widget.questions[_index];
  bool get _last => _index == widget.questions.length - 1;

  void _select(int i) {
    if (_selected != null) return;
    setState(() {
      _selected = i;
      if (i == _q.correctIndex) _correct++;
    });
  }

  Future<void> _next() async {
    if (!_last) {
      setState(() {
        _index++;
        _selected = null;
      });
      return;
    }
    setState(() => _finishing = true);
    await widget.onDone(_correct, widget.questions.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = _q;
    final answered = _selected != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.questions.length > 1) ...[
          Text(
            'Question ${_index + 1} of ${widget.questions.length}',
            style: t.labelMedium?.copyWith(color: AppTheme.accent),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_index + (answered ? 1 : 0)) / widget.questions.length,
              minHeight: 6,
              backgroundColor: AppTheme.cardBorder,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          q.prompt,
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        if (q.code.isNotEmpty) ...[
          const SizedBox(height: 12),
          CodeBlock(code: q.code),
        ],
        const SizedBox(height: 14),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              text: q.options[i],
              code: q.optionsAreCode || q.code.isNotEmpty,
              state: !answered
                  ? _OptionState.idle
                  : i == q.correctIndex
                  ? _OptionState.correct
                  : i == _selected
                  ? _OptionState.wrong
                  : _OptionState.dim,
              onTap: () => _select(i),
            ),
          ),
        if (answered) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconText.of(
                  _selected == q.correctIndex ? AppGlyph.done : AppGlyph.wrong,
                  _selected == q.correctIndex ? 'Correct!' : 'Not quite',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(q.explanation, style: t.bodyMedium?.copyWith(height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _finishing ? null : _next,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: Text(_last ? 'Finish challenge' : 'Next'),
          ),
        ],
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dim }

class _OptionTile extends StatelessWidget {
  final String text;
  final bool code;
  final _OptionState state;
  final VoidCallback onTap;
  const _OptionTile({
    required this.text,
    required this.code,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.correct => AppTheme.success,
      _OptionState.wrong => AppTheme.error,
      _ => AppTheme.cardBorder,
    };
    final base = Theme.of(context).textTheme.bodyMedium;
    return Opacity(
      opacity: state == _OptionState.dim ? 0.55 : 1,
      child: Material(
        color: state == _OptionState.idle || state == _OptionState.dim
            ? AppTheme.card
            : color.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: color,
            width: state == _OptionState.idle ? 1 : 1.6,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: state == _OptionState.idle ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: code
                        ? base?.copyWith(
                            fontFamily: 'monospace',
                            fontSize: 13.5,
                          )
                        : base,
                  ),
                ),
                if (state == _OptionState.correct)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.success,
                    size: 20,
                  ),
                if (state == _OptionState.wrong)
                  const Icon(
                    Icons.cancel_rounded,
                    color: AppTheme.error,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Concept recall: write your own explanation, reveal, self-assess.
class _ConceptRecall extends StatefulWidget {
  final DailyChallenge challenge;
  final Future<void> Function(int correct, int total) onDone;
  const _ConceptRecall({required this.challenge, required this.onDone});

  @override
  State<_ConceptRecall> createState() => _ConceptRecallState();
}

class _ConceptRecallState extends State<_ConceptRecall> {
  final _answer = TextEditingController();
  bool _revealed = false;
  bool _finishing = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _assess(bool knewIt) async {
    setState(() => _finishing = true);
    await widget.onDone(knewIt ? 1 : 0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final term = widget.challenge.term!;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Explain this term in your own words:', style: t.bodyMedium),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            term.term,
            key: const ValueKey('recall-term'),
            textAlign: TextAlign.center,
            style: t.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('recall-answer'),
          controller: _answer,
          minLines: 3,
          maxLines: 6,
          enabled: !_revealed,
          decoration: InputDecoration(
            hintText: 'Type your explanation… (it stays on your device)',
            filled: true,
            fillColor: AppTheme.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!_revealed)
          ElevatedButton.icon(
            onPressed: () => setState(() => _revealed = true),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            icon: const Icon(Icons.visibility_rounded),
            label: const Text('Reveal definition'),
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Definition',
                  style: t.labelMedium?.copyWith(color: AppTheme.accent),
                ),
                const SizedBox(height: 4),
                Text(
                  term.definition,
                  style: t.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 10),
                Text(
                  'Example',
                  style: t.labelMedium?.copyWith(color: AppTheme.accent),
                ),
                const SizedBox(height: 4),
                if (term.exampleIsCode)
                  CodeBlock(code: term.example)
                else
                  Text(
                    term.example,
                    style: t.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'How did you do?',
            textAlign: TextAlign.center,
            style: t.titleSmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _finishing ? null : () => _assess(false),
                  icon: const Icon(Icons.psychology_alt_rounded, size: 18),
                  label: const Text('Still learning'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _finishing ? null : () => _assess(true),
                  icon: const Icon(Icons.check_circle_rounded, size: 18),
                  label: const Text('I knew it'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

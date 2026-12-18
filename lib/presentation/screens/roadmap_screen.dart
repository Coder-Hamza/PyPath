import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/phase_model.dart';
import '../../services/progress_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/difficulty_badge.dart';
import 'phase_detail_screen.dart';

/// "1h 30m", "45m".
String formatMinutes(int minutes) {
  if (minutes <= 0) return '0m';
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return '${m}m';
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Minutes left in a phase (sum of unfinished topics' estimates).
int minutesLeft(PhaseModel phase) => phase.topics
    .where((t) => !t.isCompleted)
    .fold(0, (s, t) => s + t.estimatedMinutes);

int totalMinutes(PhaseModel phase) =>
    phase.topics.fold(0, (s, t) => s + t.estimatedMinutes);

/// The full learning journey as a winding path of 10 phase nodes.
class RoadmapScreen extends StatefulWidget {
  static const String routeName = '/roadmap';
  const RoadmapScreen({super.key});

  /// Height of one phase row on the path.
  static const double rowHeight = 156;

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();
  final _scroll = ScrollController();

  /// Approximate header height (used to scroll the current phase into view).
  static const double _headerHeight = 140;

  @override
  void initState() {
    super.initState();
    // Start with the current phase in view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final progress = context.read<ProgressService>();
      final index = progress.phases.indexWhere(
        (p) => p.id == progress.currentPhase.id,
      );
      final target = _headerHeight + index * RoadmapScreen.rowHeight - 120;
      _scroll.jumpTo(target.clamp(0, _scroll.position.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _openPhase(PhaseModel phase) {
    if (phase.isLocked) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Finish Phase ${phase.id - 1} to unlock "${phase.title}"',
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

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();
    final phases = progress.phases;
    final allDone = progress.completedPhasesCount == phases.length;
    final currentId = allDone ? null : progress.currentPhase.id;
    final left = phases.fold<int>(0, (s, p) => s + minutesLeft(p));
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Roadmap')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final centers = [
            for (var i = 0; i < phases.length; i++)
              Offset(
                width * (i.isEven ? 0.2 : 0.8),
                i * RoadmapScreen.rowHeight + RoadmapScreen.rowHeight / 2,
              ),
          ];
          return SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              children: [
                _RoadmapHeader(
                  percent: progress.overallProgressPercent,
                  phasesDone: progress.completedPhasesCount,
                  totalPhases: phases.length,
                  timeLeft: formatMinutes(left),
                ),
                SizedBox(
                  height: phases.length * RoadmapScreen.rowHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: RoadmapPathPainter(
                            centers: centers,
                            rowHeight: RoadmapScreen.rowHeight,
                            segmentDone: [
                              for (final p in phases) p.isCompleted,
                            ],
                            inactive: AppTheme.cardBorder,
                          ),
                        ),
                      ),
                      for (var i = 0; i < phases.length; i++) ...[
                        // Info card on the opposite side of the node.
                        Positioned(
                          top: i * RoadmapScreen.rowHeight,
                          height: RoadmapScreen.rowHeight,
                          left: i.isEven ? centers[i].dx + 44 : 14,
                          right: i.isEven ? 14 : width - centers[i].dx + 44,
                          child: Align(
                            alignment: Alignment.center,
                            child: _PhaseInfoCard(
                              phase: phases[i],
                              current: phases[i].id == currentId,
                              onTap: () => _openPhase(phases[i]),
                            ),
                          ),
                        ),
                        Positioned(
                          left: centers[i].dx - 40,
                          top: centers[i].dy - 40,
                          width: 80,
                          height: 80,
                          child: _PhaseNode(
                            phase: phases[i],
                            current: phases[i].id == currentId,
                            pulse: _pulse,
                            onTap: () => _openPhase(phases[i]),
                          ),
                        ),
                        if (phases[i].id == currentId)
                          Positioned(
                            left: centers[i].dx - 60,
                            width: 120,
                            top: centers[i].dy - 70,
                            child: const Center(child: _YouAreHere()),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                GlyphBadge.of(
                  allDone ? AppGlyph.trophy : AppGlyph.finish,
                  size: 56,
                  circle: true,
                ),
                const SizedBox(height: 8),
                Text(
                  allDone
                      ? 'You made it — AI Engineer!'
                      : 'Finish line: AI Engineer',
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoadmapHeader extends StatelessWidget {
  final int percent;
  final int phasesDone;
  final int totalPhases;
  final String timeLeft;
  const _RoadmapHeader({
    required this.percent,
    required this.phasesDone,
    required this.totalPhases,
    required this.timeLeft,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            style: t.labelSmall?.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconText.of(
                  AppGlyph.rocket,
                  'Zero',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
                IconText.of(
                  AppGlyph.robot,
                  'AI Engineer',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                stat('$percent%', 'Complete'),
                stat('$phasesDone/$totalPhases', 'Phases'),
                stat(timeLeft, 'Time left'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _YouAreHere extends StatelessWidget {
  const _YouAreHere();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('roadmap-you-are-here'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.4),
            blurRadius: 10,
          ),
        ],
      ),
      child: IconText(
        Icons.place_rounded,
        'You are here',
        iconSize: 14,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Round node: progress ring in the difficulty colour, number / lock / check.
class _PhaseNode extends StatelessWidget {
  final PhaseModel phase;
  final bool current;
  final Animation<double> pulse;
  final VoidCallback onTap;
  const _PhaseNode({
    required this.phase,
    required this.current,
    required this.pulse,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = phase.difficulty.color;
    final locked = phase.isLocked;
    final inner = Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: phase.isCompleted ? color : AppTheme.surface,
        border: Border.all(
          color: locked ? AppTheme.cardBorder : color,
          width: 2,
        ),
      ),
      child: locked
          ? Icon(Icons.lock_rounded, color: AppTheme.textMuted, size: 22)
          : phase.isCompleted
          ? const Icon(Icons.check_rounded, color: Colors.black, size: 28)
          : Text(
              '${phase.id}',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, color: color),
            ),
    );

    return Semantics(
      button: true,
      label: 'Phase ${phase.id}: ${phase.title}',
      child: GestureDetector(
        key: ValueKey('roadmap-node-${phase.id}'),
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (current)
              AnimatedBuilder(
                animation: pulse,
                builder: (_, _) => Transform.scale(
                  scale: 0.8 + pulse.value * 0.5,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.45 * (1 - pulse.value)),
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: 64,
              height: 64,
              child: CircularProgressIndicator(
                value: phase.progress,
                strokeWidth: 4,
                color: locked ? AppTheme.cardBorder : color,
                backgroundColor: AppTheme.cardBorder.withValues(alpha: 0.6),
              ),
            ),
            inner,
          ],
        ),
      ),
    );
  }
}

class _PhaseInfoCard extends StatelessWidget {
  final PhaseModel phase;
  final bool current;
  final VoidCallback onTap;
  const _PhaseInfoCard({
    required this.phase,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final left = minutesLeft(phase);
    final time = phase.isCompleted
        ? 'Done'
        : left == totalMinutes(phase)
        ? '~${formatMinutes(left)}'
        : '${formatMinutes(left)} left';
    final timeGlyph = phase.isCompleted ? AppGlyph.done : AppGlyph.timer;
    return Opacity(
      opacity: phase.isLocked ? 0.6 : 1,
      child: Material(
        color: AppTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: current ? phase.difficulty.color : AppTheme.cardBorder,
            width: current ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'PHASE ${phase.id}',
                      style: t.labelSmall?.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      phase.isLocked
                          ? Icons.lock_outline_rounded
                          : phase.isCompleted
                          ? Icons.verified_rounded
                          : Icons.lock_open_rounded,
                      size: 15,
                      color: phase.isLocked
                          ? AppTheme.textMuted
                          : phase.isCompleted
                          ? AppTheme.success
                          : AppTheme.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  phase.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: DifficultyBadge(
                    difficulty: phase.difficulty,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '${phase.progressPercent}%',
                      style: t.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: phase.difficulty.color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            timeGlyph.icon,
                            size: 13,
                            color: timeGlyph.color,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              time,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: t.labelSmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the winding path: solid gradient where the phase is done, dashed
/// grey ahead.
class RoadmapPathPainter extends CustomPainter {
  final List<Offset> centers;
  final double rowHeight;
  final List<bool> segmentDone;
  final Color inactive;

  RoadmapPathPainter({
    required this.centers,
    required this.rowHeight,
    required this.segmentDone,
    required this.inactive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i + 1 < centers.length; i++) {
      final a = centers[i], b = centers[i + 1];
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(
          a.dx,
          a.dy + rowHeight * 0.6,
          b.dx,
          b.dy - rowHeight * 0.6,
          b.dx,
          b.dy,
        );
      final done = segmentDone[i];
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = done ? 6 : 4;
      if (done) {
        paint.shader = ui.Gradient.linear(a, b, const [
          AppTheme.accent,
          AppTheme.secondary,
        ]);
        canvas.drawPath(path, paint);
      } else {
        paint.color = inactive;
        _drawDashed(canvas, path, paint);
      }
    }
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    const dash = 10.0, gap = 8.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(RoadmapPathPainter old) =>
      old.centers != centers ||
      old.segmentDone.toString() != segmentDone.toString() ||
      old.inactive != inactive;
}

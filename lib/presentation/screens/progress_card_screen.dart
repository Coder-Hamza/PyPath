import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../services/progress_service.dart';
import '../../services/user_prefs_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/pypath_logo.dart';

/// Everything shown on the progress card (built from the services).
class ProgressCardData {
  final String name;
  final int phaseId;
  final String phaseTitle;
  final Difficulty difficulty;
  final int percent;
  final int topicsDone;
  final int totalTopics;
  final int streak;
  final int bestStreak;
  final List<MapEntry<String, int>> bestScores;
  final String? goal;

  const ProgressCardData({
    required this.name,
    required this.phaseId,
    required this.phaseTitle,
    required this.difficulty,
    required this.percent,
    required this.topicsDone,
    required this.totalTopics,
    required this.streak,
    required this.bestStreak,
    required this.bestScores,
    this.goal,
  });

  factory ProgressCardData.from(ProgressService p, UserPrefsService prefs) {
    final phase = p.currentPhase;
    final goal = prefs.learningGoal;
    return ProgressCardData(
      name: prefs.displayName,
      phaseId: phase.id,
      phaseTitle: phase.title,
      difficulty: phase.difficulty,
      percent: p.overallProgressPercent,
      topicsDone: p.completedTopicsCount,
      totalTopics: p.totalTopics,
      streak: p.currentStreak,
      bestStreak: p.bestStreak,
      bestScores: p
          .topQuizScores(3)
          .map((e) => MapEntry(e.key.title, e.value))
          .toList(),
      goal: goal?.label,
    );
  }
}

/// Renders the widget behind [key] (a RepaintBoundary) to PNG bytes.
Future<Uint8List> captureBoundaryPng(
  GlobalKey key, {
  double pixelRatio = 3,
}) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('PNG encoding failed');
    return bytes.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// "My Progress Card": a shareable image summary of the learner's journey.
class ProgressCardScreen extends StatefulWidget {
  static const String routeName = '/progress-card';
  const ProgressCardScreen({super.key});

  @override
  State<ProgressCardScreen> createState() => _ProgressCardScreenState();
}

class _ProgressCardScreenState extends State<ProgressCardScreen> {
  final _cardKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share(ProgressCardData data) async {
    setState(() => _sharing = true);
    try {
      final png = await captureBoundaryPng(_cardKey);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              png,
              mimeType: 'image/png',
              name: 'pypath_progress.png',
            ),
          ],
          fileNameOverrides: const ['pypath_progress.png'],
          text:
              'My PyPath progress: ${data.percent}% • ${data.topicsDone} topics • '
              '${data.streak}-day streak 🔥 #PyPath',
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not share the card on this device.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ProgressCardData.from(
      context.watch<ProgressService>(),
      context.watch<UserPrefsService>(),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress Card')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: RepaintBoundary(
              key: _cardKey,
              child: ProgressCard(data: data),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _sharing ? null : () => _share(data),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            icon: _sharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_rounded),
            label: const Text('Share as image'),
          ),
          const SizedBox(height: 10),
          Text(
            'Set your name in Settings to show it on the card.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// The card itself (fixed 340 dp wide so the image looks the same everywhere).
class ProgressCard extends StatelessWidget {
  final ProgressCardData data;
  const ProgressCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const white = Colors.white;
    final dim = Colors.white.withValues(alpha: 0.75);

    Widget stat(String value, String label, {AppGlyph? glyph}) => Expanded(
      child: Column(
        children: [
          if (glyph != null)
            IconText(
              glyph.icon,
              value,
              iconColor: glyph.color,
              style: t.titleLarge?.copyWith(
                color: white,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(
              value,
              style: t.titleLarge?.copyWith(
                color: white,
                fontWeight: FontWeight.w700,
              ),
            ),
          Text(label, style: t.labelSmall?.copyWith(color: dim)),
        ],
      ),
    );

    return Container(
      width: 340,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navy,
            AppColors.progressCardMid,
            AppColors.progressCardEnd,
          ],
        ),
        border: Border.all(
          color: AppTheme.accent.withValues(alpha: 0.45),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PyPathLogo(size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PyPath',
                      style: t.titleMedium?.copyWith(
                        color: white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Zero to AI Engineer',
                      style: t.labelSmall?.copyWith(color: AppTheme.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            data.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.headlineSmall?.copyWith(
              color: white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (data.goal != null)
            IconText.of(
              AppGlyph.target,
              'Goal: ${data.goal}',
              style: t.bodySmall?.copyWith(color: dim),
            ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${data.percent}%',
                style: t.displaySmall?.copyWith(
                  color: white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phase ${data.phaseId}: ${data.phaseTitle}',
                        style: t.bodySmall?.copyWith(color: dim, height: 1.4),
                      ),
                      IconText(
                        data.difficulty.icon,
                        data.difficulty.label,
                        iconColor: data.difficulty.color,
                        style: t.bodySmall?.copyWith(color: dim, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: data.percent / 100,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              color: AppTheme.accent,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              stat('${data.topicsDone}/${data.totalTopics}', 'Topics'),
              stat('${data.streak}', 'Day streak', glyph: AppGlyph.streak),
              stat(
                '${data.bestStreak}',
                'Best streak',
                glyph: AppGlyph.trophy,
              ),
            ],
          ),
          if (data.bestScores.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Best quiz scores',
              style: t.labelLarge?.copyWith(
                color: white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            for (final s in data.bestScores)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: dim),
                      ),
                    ),
                    Text(
                      '${s.value}%',
                      style: t.bodySmall?.copyWith(
                        color: AppTheme.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

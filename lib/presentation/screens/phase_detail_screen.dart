import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/notes_service.dart';
import '../../services/progress_service.dart';
import '../widgets/progress_bar.dart';
import '../widgets/topic_tile.dart';
import 'topic_screen.dart';

/// Lists every topic in a phase, with the phase's progress at the top.
class PhaseDetailScreen extends StatelessWidget {
  static const String routeName = '/phase';

  final int phaseId;

  const PhaseDetailScreen({super.key, required this.phaseId});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ProgressService>();
    final notes = context.watch<NotesService>();
    final phase = service.phaseById(phaseId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Phase ${phase.id}')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---------------- Header ----------------
          FadeInDown(
            duration: const Duration(milliseconds: 500),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: phase.isCompleted
                      ? AppTheme.success.withValues(alpha: 0.5)
                      : AppTheme.accent.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: phase.isCompleted
                              ? AppTheme.successGradient
                              : AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(phase.icon, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              phase.title,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (phase.isCompleted)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppTheme.success,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Phase completed',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppTheme.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    phase.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        '${phase.completedTopics}/${phase.totalTopics} topics',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${phase.progressPercent}%',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GradientProgressBar(
                    value: phase.progress,
                    height: 10,
                    gradient: phase.isCompleted
                        ? AppTheme.successGradient
                        : AppTheme.primaryGradient,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Topics',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Read each topic, then pass its quiz (${ProgressService.passPercent}%+) to complete it.',
            style: textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 14),

          // ---------------- Topics ----------------
          for (var i = 0; i < phase.topics.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FadeInUp(
                delay: Duration(milliseconds: 60 * i),
                duration: const Duration(milliseconds: 450),
                from: 30,
                child: TopicTile(
                  topic: phase.topics[i],
                  index: i,
                  quizScore: service.quizScore(phase.topics[i].id),
                  isBookmarked: service.isBookmarked(phase.topics[i].id),
                  hasNote: notes.hasNote(phase.topics[i].id),
                  onTap: () => TopicScreen.open(context, phase.topics[i].id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

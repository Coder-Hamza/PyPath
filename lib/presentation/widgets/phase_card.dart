import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/phase_model.dart';
import 'difficulty_badge.dart';
import 'progress_bar.dart';

/// Card for one phase on the home screen.
/// Shows number, title, topic progress and a lock / check / arrow status.
class PhaseCard extends StatelessWidget {
  final PhaseModel phase;
  final VoidCallback onTap;

  /// Long press: quick preview (optional).
  final VoidCallback? onLongPress;

  const PhaseCard({
    super.key,
    required this.phase,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locked = phase.isLocked;
    final completed = phase.isCompleted;

    final Color borderColor = completed
        ? AppTheme.success.withValues(alpha: 0.55)
        : locked
        ? AppTheme.cardBorder
        : AppTheme.accent.withValues(alpha: 0.45);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: locked ? 0.55 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: locked
                  ? null
                  : [
                      BoxShadow(
                        color: (completed ? AppTheme.success : AppTheme.accent)
                            .withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PhaseBadge(phase: phase),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PHASE ${phase.id}',
                          style: textTheme.labelSmall?.copyWith(
                            color: locked
                                ? AppTheme.textMuted
                                : AppTheme.accent,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          phase.title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DifficultyBadge(
                          difficulty: phase.difficulty,
                          compact: true,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          phase.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: GradientProgressBar(
                                value: phase.progress,
                                height: 6,
                                gradient: completed
                                    ? AppTheme.successGradient
                                    : AppTheme.primaryGradient,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${phase.completedTopics}/${phase.totalTopics} topics',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _StatusIcon(locked: locked, completed: completed),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  final PhaseModel phase;
  const _PhaseBadge({required this.phase});

  @override
  Widget build(BuildContext context) {
    final locked = phase.isLocked;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: locked
            ? null
            : (phase.isCompleted
                  ? AppTheme.successGradient
                  : AppTheme.primaryGradient),
        color: locked ? AppTheme.cardBorder : null,
      ),
      child: Icon(
        phase.icon,
        color: locked ? AppTheme.textMuted : Colors.white,
        size: 26,
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final bool locked;
  final bool completed;
  const _StatusIcon({required this.locked, required this.completed});

  @override
  Widget build(BuildContext context) {
    final Widget icon;
    if (completed) {
      icon = Container(
        key: const ValueKey('done'),
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: AppTheme.success,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, color: AppTheme.background, size: 18),
      );
    } else if (locked) {
      icon = const Icon(
        Icons.lock_rounded,
        key: ValueKey('locked'),
        color: AppTheme.textMuted,
        size: 24,
      );
    } else {
      icon = const Icon(
        Icons.arrow_forward_ios_rounded,
        key: ValueKey('open'),
        color: AppTheme.accent,
        size: 18,
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: icon,
    );
  }
}

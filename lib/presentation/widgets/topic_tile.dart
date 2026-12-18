import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/difficulty.dart';
import '../../domain/models/topic_model.dart';
import 'app_icons.dart';
import 'difficulty_badge.dart';

/// A row representing a single topic (phase detail, search, bookmarks).
class TopicTile extends StatelessWidget {
  final TopicModel topic;
  final int index;
  final int? quizScore;
  final bool isBookmarked;

  /// The learner wrote a personal note on this topic.
  final bool hasNote;

  /// When set (search / bookmarks), shown above the title, e.g. "Phase 3 • SQL".
  final String? phaseLabel;

  /// Topic belongs to a phase that is still locked.
  final bool isLocked;

  final VoidCallback onTap;

  const TopicTile({
    super.key,
    required this.topic,
    required this.index,
    required this.onTap,
    this.quizScore,
    this.isBookmarked = false,
    this.hasNote = false,
    this.phaseLabel,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completed = topic.isCompleted;

    final String subtitle;
    // A trophy icon goes before the "Best …%" subtitle.
    final showTrophy = !isLocked && quizScore != null;
    if (isLocked) {
      subtitle = 'Locked • finish earlier phases first';
    } else if (completed) {
      subtitle = 'Completed${quizScore != null ? ' • Best $quizScore%' : ''}';
    } else if (quizScore != null) {
      subtitle = 'Best $quizScore% • Try again';
    } else {
      subtitle =
          '~${topic.estimatedMinutes} min • ${topic.quiz.length} questions';
    }

    final Color ring = isLocked
        ? AppTheme.textMuted
        : (completed ? AppTheme.success : AppTheme.accent);

    return Opacity(
      opacity: isLocked ? 0.6 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: completed && !isLocked
                    ? AppTheme.success.withValues(alpha: 0.45)
                    : AppTheme.cardBorder,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ring.withValues(alpha: 0.13),
                    border: Border.all(color: ring, width: 1.4),
                  ),
                  child: isLocked
                      ? const Icon(
                          Icons.lock_rounded,
                          color: AppTheme.textMuted,
                          size: 18,
                        )
                      : completed
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppTheme.success,
                          size: 22,
                        )
                      : Text(
                          '${index + 1}',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (phaseLabel != null)
                        Text(
                          phaseLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Text(
                        topic.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      DifficultyBadge(
                        difficulty: topic.difficulty,
                        compact: true,
                      ),
                      const SizedBox(height: 4),
                      if (showTrophy)
                        IconText(
                          AppGlyph.trophy.icon,
                          subtitle,
                          iconColor: AppGlyph.trophy.color,
                          iconSize: 15,
                          style: textTheme.bodySmall?.copyWith(
                            color: completed
                                ? AppTheme.success
                                : AppTheme.textSecondary,
                          ),
                        )
                      else
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: completed && !isLocked
                                ? AppTheme.success
                                : AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (hasNote)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Tooltip(
                      message: 'Has your note',
                      child: Icon(
                        Icons.sticky_note_2_rounded,
                        color: AppTheme.warning,
                        size: 18,
                      ),
                    ),
                  ),
                if (isBookmarked)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.bookmark_rounded,
                      color: AppTheme.secondary,
                      size: 20,
                    ),
                  ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

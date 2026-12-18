import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'phase_model.dart';
import 'topic_model.dart';

/// How hard a topic is, based on its phase:
/// Phase 1-2 Beginner, 3-5 Intermediate, 6-10 Advanced.
enum Difficulty {
  beginner('Beginner', '🟢', AppColors.success),
  intermediate('Intermediate', '🟡', AppColors.warning),
  advanced('Advanced', '🔴', AppColors.error);

  final String label;
  final String emoji;
  final Color color;
  const Difficulty(this.label, this.emoji, this.color);

  /// Sprout → rising → diamond.
  IconData get icon => switch (this) {
    Difficulty.beginner => Icons.spa_rounded,
    Difficulty.intermediate => Icons.trending_up_rounded,
    Difficulty.advanced => Icons.diamond_rounded,
  };

  static Difficulty forPhase(int phaseId) {
    if (phaseId <= 2) return Difficulty.beginner;
    if (phaseId <= 5) return Difficulty.intermediate;
    return Difficulty.advanced;
  }

  /// Topic ids look like "p7_t3" → phase 7.
  static Difficulty forTopicId(String topicId) {
    final match = RegExp(r'^p(\d+)_').firstMatch(topicId);
    return forPhase(match == null ? 1 : int.parse(match.group(1)!));
  }

  static Difficulty? fromName(String? name) {
    for (final d in values) {
      if (d.name == name) return d;
    }
    return null;
  }
}

extension PhaseDifficulty on PhaseModel {
  Difficulty get difficulty => Difficulty.forPhase(id);
}

extension TopicDifficulty on TopicModel {
  Difficulty get difficulty => Difficulty.forTopicId(id);
}

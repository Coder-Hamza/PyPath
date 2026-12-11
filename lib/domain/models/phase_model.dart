import 'package:flutter/material.dart';

import 'topic_model.dart';

/// A learning phase (1–10). Phases unlock one after another.
class PhaseModel {
  final int id;
  final String title;
  final String description;
  final IconData icon;
  final List<TopicModel> topics;
  final bool isLocked;
  final bool isCompleted;

  /// Fraction of completed topics, from 0.0 to 1.0.
  final double progress;

  const PhaseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.topics,
    this.isLocked = true,
    this.isCompleted = false,
    this.progress = 0.0,
  });

  int get totalTopics => topics.length;

  int get completedTopics => topics.where((t) => t.isCompleted).length;

  int get progressPercent => (progress * 100).round();

  PhaseModel copyWith({
    int? id,
    String? title,
    String? description,
    IconData? icon,
    List<TopicModel>? topics,
    bool? isLocked,
    bool? isCompleted,
    double? progress,
  }) {
    return PhaseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      topics: topics ?? this.topics,
      isLocked: isLocked ?? this.isLocked,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
    );
  }
}

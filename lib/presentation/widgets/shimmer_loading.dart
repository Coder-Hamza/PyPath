import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_theme.dart';

/// Shimmer wrapper using the app's dark palette.
class AppShimmer extends StatelessWidget {
  final Widget child;
  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.card,
      highlightColor: AppTheme.cardBorder.withValues(alpha: 0.95),
      period: const Duration(milliseconds: 1300),
      child: child,
    );
  }
}

/// A grey rounded placeholder box (paint it inside [AppShimmer]).
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Generic list placeholder: shimmering cards (loading / refreshing).
class ListSkeleton extends StatelessWidget {
  final int items;
  final double itemHeight;
  const ListSkeleton({super.key, this.items = 6, this.itemHeight = 72});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        key: const ValueKey('list-skeleton'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: items,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, _) => SkeletonBox(height: itemHeight, radius: 16),
      ),
    );
  }
}

/// Placeholder for the home dashboard (shown during pull-to-refresh).
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 34)),
                SizedBox(width: 60),
                SkeletonBox(width: 70, height: 34),
              ],
            ),
            SizedBox(height: 16),
            SkeletonBox(height: 12, radius: 6),
            SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 72, radius: 16)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 72, radius: 16)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 72, radius: 16)),
              ],
            ),
            SizedBox(height: 16),
            SkeletonBox(height: 70, radius: 16),
          ],
        ),
      ),
    );
  }
}

/// Placeholder chat bubbles (while history loads).
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < 5; i++)
            Align(
              alignment: i.isEven
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SkeletonBox(
                  width: w * (i.isEven ? 0.7 : 0.5),
                  height: i.isEven ? 84 : 44,
                  radius: 18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "PyPath AI is thinking…" bubble with shimmering lines.
class ThinkingBubble extends StatelessWidget {
  const ThinkingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: w * 0.68,
        margin: const EdgeInsets.only(bottom: 12, right: 40),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'PyPath AI is thinking…',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Shimmer.fromColors(
              baseColor: AppTheme.cardBorder,
              highlightColor: AppTheme.accent.withValues(alpha: 0.35),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 10, radius: 5),
                  SizedBox(height: 8),
                  SkeletonBox(width: 150, height: 10, radius: 5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

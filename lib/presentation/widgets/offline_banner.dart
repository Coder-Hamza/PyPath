import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../services/connectivity_service.dart';

/// Wraps the whole app: when the device is offline, an "Offline Mode" bar
/// slides in at the top of every screen. Lessons, quizzes, notes, glossary
/// and progress all keep working offline; only the AI chat needs internet.
class OfflineBanner extends StatelessWidget {
  final Widget child;
  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<ConnectivityService>().isOffline;
    final mq = MediaQuery.of(context);

    return Column(
      children: [
        ClipRect(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: offline
                ? Material(
                    color: AppTheme.warning,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        mq.padding.top + 6,
                        16,
                        6,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 16,
                            color: AppColors.offlineBannerText,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Offline Mode — lessons, quizzes & notes still work',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppColors.offlineBannerText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ),
        Expanded(
          child: MediaQuery(
            // The banner already covers the status bar area.
            data: offline ? mq.removePadding(removeTop: true) : mq,
            child: child,
          ),
        ),
      ],
    );
  }
}

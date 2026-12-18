import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Visual flavour of a code panel.
enum CodeBlockVariant { normal, wrong, correct }

/// Dark code panel with a header bar, horizontal scrolling and a copy button.
class CodeBlock extends StatelessWidget {
  final String code;
  final CodeBlockVariant variant;

  /// Optional label shown in the header (e.g. "Wrong" / "Correct").
  final String? label;
  final bool showCopy;
  final double fontSize;

  /// When set, a "Try it" button opens the code playground.
  final VoidCallback? onTryIt;

  /// Shows a pin "Save to My Snippets" button when set.
  final VoidCallback? onSave;

  const CodeBlock({
    super.key,
    required this.code,
    this.variant = CodeBlockVariant.normal,
    this.label,
    this.showCopy = true,
    this.fontSize = 13,
    this.onTryIt,
    this.onSave,
  });

  Color get _accent => switch (variant) {
    CodeBlockVariant.normal => AppTheme.cardBorder,
    CodeBlockVariant.wrong => AppTheme.error,
    CodeBlockVariant.correct => AppTheme.success,
  };

  @override
  Widget build(BuildContext context) {
    final isTinted = variant != CodeBlockVariant.normal;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.codeBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTinted
              ? _accent.withValues(alpha: 0.6)
              : AppTheme.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
            constraints: const BoxConstraints(minHeight: 40),
            decoration: BoxDecoration(
              color: isTinted
                  ? _accent.withValues(alpha: 0.12)
                  : AppTheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                if (variant == CodeBlockVariant.normal) ...const [
                  _Dot(color: AppColors.windowDotRed),
                  _Dot(color: AppColors.windowDotYellow),
                  _Dot(color: AppColors.windowDotGreen),
                ] else
                  Icon(
                    variant == CodeBlockVariant.wrong
                        ? Icons.close_rounded
                        : Icons.check_rounded,
                    color: _accent,
                    size: 18,
                  ),
                if (label != null) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isTinted ? _accent : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                // Actions shrink instead of overflowing on narrow screens.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onSave != null)
                          IconButton(
                            tooltip: 'Save to My Snippets',
                            onPressed: onSave,
                            visualDensity: VisualDensity.compact,
                            color: AppTheme.textSecondary,
                            icon: const Icon(Icons.push_pin_outlined, size: 17),
                          ),
                        if (onTryIt != null)
                          TextButton.icon(
                            onPressed: onTryIt,
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.accent,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Try it',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (showCopy)
                          TextButton.icon(
                            onPressed: () => _copy(context),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.textSecondary,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text(
                              'Copy',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              code,
              style: AppTheme.codeStyle(fontSize: fontSize),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Code copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

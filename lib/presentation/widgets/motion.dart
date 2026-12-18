import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'app_icons.dart';
import 'celebration_overlay.dart';

/// Micro-interaction wrapper: shrinks slightly while pressed and lifts on
/// mouse hover (web / desktop). Works around any tappable child.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Scale while pressed.
  final double pressedScale;

  /// Lift on hover (in logical pixels).
  final double hoverLift;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.97,
    this.hoverLift = 3,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? widget.pressedScale : (_hovered ? 1.01 : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            transform: Matrix4.translationValues(
              0,
              _hovered && !_pressed ? -widget.hoverLift : 0,
              0,
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              scale: scale,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A number that counts up (or down) smoothly to [value].
class CountUpText extends StatefulWidget {
  final int value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  /// Start counting from this value the first time (default: 0).
  final int? from;

  const CountUpText(
    this.value, {
    super.key,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.from,
  });

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> {
  late int _begin = widget.from ?? 0;

  @override
  void didUpdateWidget(CountUpText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _begin = old.value;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.value),
      tween: Tween(begin: _begin.toDouble(), end: widget.value.toDouble()),
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(
        '${widget.prefix}${v.round()}${widget.suffix}',
        style: widget.style,
      ),
    );
  }
}

/// Flame icon that flickers (scale + slight tilt) — shown while on a streak.
class AnimatedFlame extends StatefulWidget {
  final double size;
  const AnimatedFlame({super.key, this.size = 16});

  @override
  State<AnimatedFlame> createState() => _AnimatedFlameState();
}

class _AnimatedFlameState extends State<AnimatedFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(_c.value);
        return Transform.rotate(
          angle: (v - 0.5) * 0.18,
          alignment: Alignment.bottomCenter,
          child: Transform.scale(
            scale: 0.92 + v * 0.16,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
      },
      child: Icon(
        AppGlyph.streak.icon,
        size: widget.size * 1.15,
        color: AppGlyph.streak.color,
      ),
    );
  }
}

/// Small confetti burst over the whole screen (removes itself).
void showConfettiBurst(BuildContext context, {int particles = 70}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: ConfettiBurst(
        particleCount: particles,
        duration: const Duration(milliseconds: 2600),
      ),
    ),
  );
  overlay.insert(entry);
  Future<void>.delayed(const Duration(milliseconds: 2700), () {
    if (entry.mounted) entry.remove();
  });
}

/// Friendly error page with an illustration and retry button.
class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final VoidCallback? onSecondary;
  final String? secondaryLabel;

  const ErrorView({
    super.key,
    this.title = 'Oops — something went wrong',
    this.message = "Don't worry, your progress is safe. Please try again.",
    this.onRetry,
    this.retryLabel = 'Try again',
    this.onSecondary,
    this.secondaryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.error.withValues(alpha: 0.25),
                      AppTheme.error.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(
                    color: AppTheme.error.withValues(alpha: 0.5),
                  ),
                ),
                alignment: Alignment.center,
                child: GlyphBadge.of(AppGlyph.crash, size: 64, circle: true),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            if (onRetry != null)
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel),
              ),
            if (onSecondary != null && secondaryLabel != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Words-per-minute based read time for lesson text.
int estimateReadMinutes(Iterable<String> texts, {int wordsPerMinute = 200}) {
  var words = 0;
  for (final t in texts) {
    words += t.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }
  return math.max(1, (words / wordsPerMinute).ceil());
}

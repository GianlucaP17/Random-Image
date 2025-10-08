import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:math' show min;
import 'dart:async';

class TopOverlayService {
  OverlayEntry? _entry;
  DateTime? _shownAt;
  Timer? _delayedHideTimer;

  void hide(BuildContext context, {bool force = false}) {
    if (_entry == null) return;

    // If force, remove immediately
    if (force) {
      _entry?.remove();
      _entry = null;
      _delayedHideTimer?.cancel();
      _delayedHideTimer = null;
      return;
    }

    const minVisible = Duration(milliseconds: 500);
    final shownFor = DateTime.now().difference(_shownAt ?? DateTime.now());
    final remaining = minVisible - shownFor;

    _delayedHideTimer?.cancel();
    if (!remaining.isNegative) {
      _delayedHideTimer = Timer(remaining, () {
        _entry?.remove();
        _entry = null;
      });
    } else {
      _entry?.remove();
      _entry = null;
    }
  }

  void _show(BuildContext context, Widget child) {
    // Immediately remove previous entry (do not enforce min time on replacement)
    hide(context, force: true);
    _shownAt = DateTime.now();
    _delayedHideTimer?.cancel();
    _delayedHideTimer = null;
    final entry = OverlayEntry(
      builder:
          (ctx) => SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    _entry = entry;
  }

  void showLoading(BuildContext context) {
    final theme = Theme.of(context);
    _show(
      context,
      _TopToast(
        background: theme.colorScheme.surfaceVariant,
        foreground: theme.colorScheme.onSurfaceVariant,
        leading: const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        text: 'Loading new image...',
        actions: [
          TextButton(onPressed: () => hide(context), child: const Text('Hide')),
        ],
      ),
    );
  }

  void showError(
    BuildContext context,
    String message, {
    required VoidCallback onRetry,
  }) {
    final theme = Theme.of(context);
    _show(
      context,
      _TopToast(
        background: theme.colorScheme.errorContainer,
        foreground: theme.colorScheme.onErrorContainer,
        leading: Icon(
          Icons.error_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
        text: message,
        actions: [
          TextButton(onPressed: onRetry, child: const Text('Retry')),
          TextButton(
            onPressed: () => hide(context),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }
}

class _TopToast extends StatelessWidget {
  final Color background;
  final Color? foreground;
  final Widget leading;
  final String text;
  final List<Widget> actions;
  const _TopToast({
    required this.background,
    this.foreground,
    required this.leading,
    required this.text,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? Theme.of(context).colorScheme.onSurface;
    return TweenAnimationBuilder<Offset>(
      duration: const Duration(milliseconds: 250),
      tween: Tween(begin: const Offset(0, -1), end: Offset.zero),
      builder:
          (context, offset, child) =>
              FractionalTranslation(translation: offset, child: child),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        color: background,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: fg),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                for (final a in actions) ...[const SizedBox(width: 8), a],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

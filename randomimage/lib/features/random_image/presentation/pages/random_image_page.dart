import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:randomimage/app/di/providers.dart';
import 'dart:math' show min;
import 'dart:async';

import 'package:randomimage/features/random_image/presentation/state/random_image_controller.dart';
import 'package:randomimage/features/random_image/presentation/widgets/image_square.dart';

class RandomImagePage extends ConsumerWidget {
  const RandomImagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(randomImageControllerProvider);
    final vm = async.valueOrNull;
    final theme = Theme.of(context);

    // Colore di sfondo animato (fallback al surface corrente)
    final bg = vm?.bgColor ?? theme.colorScheme.surface;

    // Listen to state changes to show top banners (loading/error)
    ref.listen<AsyncValue<ImageViewModel?>>(randomImageControllerProvider, (
      prev,
      next,
    ) {
      // Show loading overlay only when refreshing (we had a value before)
      if ((prev?.hasValue ?? false) && next.isLoading) {
        ref.read(topOverlayServiceProvider).hide(context, force: true);
        ref.read(topOverlayServiceProvider).showLoading(context);
        return;
      }

      if (next.hasError) {
        ref.read(topOverlayServiceProvider).hide(context, force: true);
        final msg = next.error?.toString() ?? 'Unknown error';
        ref
            .read(topOverlayServiceProvider)
            .showError(
              context,
              msg,
              onRetry:
                  () =>
                      ref
                          .read(randomImageControllerProvider.notifier)
                          .refresh(),
            );
        return;
      }

      if (next.hasValue) {
        // Success: hide any overlay
        ref.read(topOverlayServiceProvider).hide(context);
      }
    });

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        color: bg,
        child: SafeArea(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size =
                    min(constraints.maxWidth, constraints.maxHeight) * 0.7;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Area immagine quadrata
                    SizedBox(
                      width: size,
                      height: size,
                      child: ImageSquare(async: async, vm: vm),
                    ),
                    const SizedBox(height: 24),
                    // Pulsante "Another"
                    Semantics(
                      button: true,
                      label: 'Load another image',
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(randomImageControllerProvider.notifier)
                              .refresh();
                        },
                        icon: const Icon(Icons.shuffle),
                        label: const Text('Another'),
                      ),
                    ),
                    // Error hint non invasivo se c'è un errore ma abbiamo ancora un'immagine
                    if (async.hasError && vm != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load a new image. Please try again.',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

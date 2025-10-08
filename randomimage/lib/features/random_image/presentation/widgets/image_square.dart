import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:math' show min;
import 'dart:async';

import 'package:randomimage/features/random_image/presentation/state/random_image_controller.dart';

class ImageSquare extends StatelessWidget {
  final AsyncValue<ImageViewModel?> async;
  final ImageViewModel? vm;
  const ImageSquare({required this.async, required this.vm});

  @override
  Widget build(BuildContext context) {
    // Se è il primissimo loading e non abbiamo ancora dati
    if (async.isLoading && vm == null) {
      return const _LoadingBox();
    }

    // Se errore e nessun dato precedente, mostra stato di errore
    if (async.hasError && vm == null) {
      return const _ErrorBox();
    }

    // Se abbiamo un'immagine (anche mentre stiamo caricando una nuova), mostriamola
    if (vm != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: vm!.url.toString(),
              fit: BoxFit.cover,

              fadeInDuration: const Duration(milliseconds: 250),
              placeholder: (context, url) => const _LoadingBox(),
              errorWidget: (context, url, error) => const _ErrorBox(),
            ),
          ),
        ],
      );
    }

    // Fallback improbabile
    return const _ErrorBox();
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(height: 8),
            Text(
              'Oops! Could not load image',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:randomimage/features/random_image/domain/services/color_extractor.dart';

class UnsplashColorExtractor implements ColorExtractor {
  @override
  Future<Color> dominantColor(Uri imageUrl) async {
    try {
      final provider = ResizeImage(
        CachedNetworkImageProvider(imageUrl.toString()),
        width: 256,
        height: 256,
      );
      final palette = await PaletteGenerator.fromImageProvider(
        provider,
        maximumColorCount: 16,
      );
      return palette.dominantColor?.color ?? const Color(0xFF121212);
    } catch (_) {
      return const Color(0xFF121212);
    }
  }
}

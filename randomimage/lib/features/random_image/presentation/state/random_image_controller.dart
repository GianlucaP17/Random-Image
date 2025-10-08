import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:randomimage/app/di/providers.dart';
import 'package:randomimage/features/random_image/domain/services/color_extractor.dart';
import 'dart:math' show min;
import 'dart:async';

import 'package:randomimage/features/random_image/domain/usecases/get_random_image.dart';

class ImageViewModel {
  final Uri url;
  final Color bgColor;
  const ImageViewModel({required this.url, required this.bgColor});
}

final randomImageControllerProvider =
    AsyncNotifierProvider<RandomImageController, ImageViewModel?>(
      RandomImageController.new,
    );

class RandomImageController extends AsyncNotifier<ImageViewModel?> {
  late final GetRandomImage _getRandomImage;
  late final ColorExtractor _colorExtractor;

  @override
  Future<ImageViewModel?> build() async {
    _getRandomImage = ref.read(getRandomImageProvider);
    _colorExtractor = ref.read(colorExtractorProvider);
    return _load();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<ImageViewModel> _load() async {
    final res = await _getRandomImage();
    return res.fold<Future<ImageViewModel>>(
      ok: (img) async {
        final color = await _colorExtractor.dominantColor(img.url);
        return ImageViewModel(url: img.url, bgColor: color);
      },
      err: (f) async {
        throw Exception(f?.message ?? 'Unknown error');
      },
    );
  }
}

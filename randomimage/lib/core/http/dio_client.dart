import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:math' show min;
import 'dart:async';

Dio buildDioClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://november7-730026606190.europe-west1.run.app',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    LogInterceptor(
      request: false,
      requestBody: false,
      responseBody: false,
      error: true,
    ),
  );

  return dio;
}

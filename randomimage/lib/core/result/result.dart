import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:math' show min;
import 'dart:async';

import 'package:randomimage/core/errors/failure.dart';

@pragma('vm:prefer-inline')
class Result<T> {
  final T? value;
  final Failure? failure;
  const Result._(this.value, this.failure);

  const Result.ok(T v) : value = v, failure = null;
  const Result.err(Failure f) : value = null, failure = f;

  bool get isOk => failure == null;
  bool get isErr => failure != null;

  R fold<R>({
    required R Function(Failure failure) err,
    required R Function(T value) ok,
  }) {
    return isOk ? ok(value as T) : err(failure as Failure);
  }

  // Functional helpers
  Result<R> map<R>(R Function(T v) f) {
    return isOk ? Result.ok(f(value as T)) : Result.err(failure as Failure);
  }

  Result<R> flatMap<R>(Result<R> Function(T v) f) {
    return isOk ? f(value as T) : Result.err(failure as Failure);
  }

  T getOrElse(T Function(Failure f) orElse) {
    return isOk ? value as T : orElse(failure as Failure);
  }
}

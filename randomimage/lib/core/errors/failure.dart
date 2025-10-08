import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:math' show min;
import 'dart:async';

@immutable
sealed class Failure {
  final String? message;
  const Failure({this.message});
}

final class NetworkFailure extends Failure {
  final int? statusCode;
  const NetworkFailure({this.statusCode, super.message});
}

final class ParsingFailure extends Failure {
  const ParsingFailure({super.message});
}

final class ServerFailure extends Failure {
  const ServerFailure({super.message});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.message});
}

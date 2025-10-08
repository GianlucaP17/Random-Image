import 'package:dio/dio.dart';
import 'package:randomimage/core/errors/dio_error_mapper.dart';
import 'package:randomimage/core/errors/failure.dart';
import 'package:randomimage/core/result/result.dart';
import 'package:randomimage/features/random_image/data/datasources/random_image_remote_ds.dart';
import 'package:randomimage/features/random_image/data/dto/random_image_dto.dart';
import 'package:randomimage/features/random_image/data/mapper/random_image_mapper.dart';
import 'package:randomimage/features/random_image/domain/entities/image_url.dart';
import 'dart:math' show min;
import 'dart:async';

import 'package:randomimage/features/random_image/domain/repositories/image_repository.dart';

class ImageRepositoryImpl implements ImageRepository {
  final RandomImageRemoteDataSource ds;
  final RandomImageMapper mapper;
  const ImageRepositoryImpl({required this.ds, required this.mapper});

  @override
  Future<Result<ImageUrl>> getRandomImage() async {
    try {
      final dto = await ds.fetchRandom();
      return Result.ok(
        mapper.toEntity(dto as RandomImageDto),
      ); // inferisce <ImageUrl>
    } on DioException catch (e) {
      return Result<ImageUrl>.err(mapDioError(e));
    } on FormatException catch (e) {
      return Result<ImageUrl>.err(ParsingFailure(message: e.message));
    } catch (_) {
      return Result<ImageUrl>.err(
        const UnknownFailure(message: 'Unexpected error'),
      );
    }
  }
}

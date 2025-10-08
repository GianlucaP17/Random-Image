import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:randomimage/core/http/dio_client.dart';
import 'package:randomimage/features/random_image/data/datasources/random_image_remote_ds.dart';
import 'package:randomimage/features/random_image/data/mapper/random_image_mapper.dart';
import 'package:randomimage/features/random_image/data/remote/api/random_image_api.dart';
import 'package:randomimage/features/random_image/data/repositories/image_repository_impl.dart';
import 'package:randomimage/features/random_image/data/services/unsplash_color_extractor.dart';
import 'package:randomimage/features/random_image/domain/repositories/image_repository.dart';
import 'package:randomimage/features/random_image/domain/services/color_extractor.dart';
import 'package:randomimage/features/random_image/domain/usecases/get_random_image.dart';
import 'package:randomimage/features/random_image/presentation/widgets/overlays.dart';

final dioProvider = Provider<Dio>((ref) => buildDioClient());
final randomImageApiProvider = Provider<RandomImageApi>(
  (ref) => RandomImageApi(ref.read(dioProvider)),
);
final randomImageRemoteDsProvider = Provider<RandomImageRemoteDataSource>(
  (ref) => RandomImageRemoteDataSourceImpl(ref.read(randomImageApiProvider)),
);
final randomImageMapperProvider = Provider((ref) => const RandomImageMapper());
final imageRepositoryProvider = Provider<ImageRepository>(
  (ref) => ImageRepositoryImpl(
    ds: ref.read(randomImageRemoteDsProvider),
    mapper: ref.read(randomImageMapperProvider),
  ),
);
final colorExtractorProvider = Provider<ColorExtractor>(
  (ref) => UnsplashColorExtractor(),
);
final topOverlayServiceProvider = Provider<TopOverlayService>(
  (ref) => TopOverlayService(),
);
final getRandomImageProvider = Provider<GetRandomImage>(
  (ref) => GetRandomImage(ref.read(imageRepositoryProvider)),
);

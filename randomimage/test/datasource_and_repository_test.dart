import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:randomimage/core/errors/failure.dart';
import 'package:randomimage/features/random_image/data/datasources/random_image_remote_ds.dart';
import 'package:randomimage/features/random_image/data/dto/random_image_dto.dart';
import 'package:randomimage/features/random_image/data/mapper/random_image_mapper.dart';
import 'package:randomimage/features/random_image/data/remote/api/random_image_api.dart';
import 'package:randomimage/features/random_image/data/repositories/image_repository_impl.dart';

class _MockApi extends Mock implements RandomImageApi {}

class _MockDs extends Mock implements RandomImageRemoteDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/image/'));
  });

  group('RandomImageRemoteDataSourceImpl', () {
    test('delegates to api.getRandomImage', () async {
      final api = _MockApi();
      final ds = RandomImageRemoteDataSourceImpl(api);
      when(
        () => api.getRandomImage(),
      ).thenAnswer((_) async => const RandomImageDto(url: 'https://x/y.jpg'));

      final dto = await ds.fetchRandom();
      expect(dto.url, 'https://x/y.jpg');
      verify(() => api.getRandomImage()).called(1);
    });
  });

  group('ImageRepositoryImpl', () {
    test('success maps dto → entity', () async {
      final ds = _MockDs();
      final repo = ImageRepositoryImpl(
        ds: ds,
        mapper: const RandomImageMapper(),
      );
      when(() => ds.fetchRandom()).thenAnswer(
        (_) async => const RandomImageDto(url: 'https://example.com/img.jpg'),
      );

      final res = await repo.getRandomImage();
      expect(res.isOk, true);
      expect(res.value!.url.toString(), 'https://example.com/img.jpg');
    });

    test('DioException is mapped by mapDioError', () async {
      final ds = _MockDs();
      final repo = ImageRepositoryImpl(
        ds: ds,
        mapper: const RandomImageMapper(),
      );
      when(() => ds.fetchRandom()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/image/'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final res = await repo.getRandomImage();
      expect(res.isErr, true);
      expect(res.failure, isA<NetworkFailure>());
    });

    test('FormatException → ParsingFailure', () async {
      final ds = _MockDs();
      final repo = ImageRepositoryImpl(
        ds: ds,
        mapper: const RandomImageMapper(),
      );
      when(() => ds.fetchRandom()).thenThrow(const FormatException('bad'));

      final res = await repo.getRandomImage();
      expect(res.isErr, true);
      expect(res.failure, isA<ParsingFailure>());
    });
  });
}

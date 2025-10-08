import 'package:randomimage/features/random_image/data/dto/random_image_dto.dart';
import 'package:randomimage/features/random_image/data/remote/api/random_image_api.dart';

abstract interface class RandomImageRemoteDataSource {
  Future<RandomImageDto> fetchRandom();
}

class RandomImageRemoteDataSourceImpl implements RandomImageRemoteDataSource {
  final RandomImageApi api;
  const RandomImageRemoteDataSourceImpl(this.api);
  @override
  Future<RandomImageDto> fetchRandom() => api.getRandomImage();
}

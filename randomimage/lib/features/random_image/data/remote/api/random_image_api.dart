import 'package:dio/dio.dart';
import 'package:randomimage/features/random_image/data/dto/random_image_dto.dart';

class RandomImageApi {
  final Dio _dio;
  RandomImageApi(this._dio);

  Future<RandomImageDto> getRandomImage() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/image/');
      final data = res.data;
      if (data == null || data['url'] == null) {
        throw const FormatException('Malformed payload');
      }
      return RandomImageDto.fromJson(data);
    } on DioException catch (e) {
      // Rilancio per mappare a livello repository
      throw e;
    }
  }
}

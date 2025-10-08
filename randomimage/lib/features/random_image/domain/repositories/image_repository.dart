import 'package:randomimage/core/result/result.dart';
import 'package:randomimage/features/random_image/domain/entities/image_url.dart';

abstract interface class ImageRepository {
  Future<Result<ImageUrl>> getRandomImage();
}

import 'package:randomimage/core/result/result.dart';
import 'package:randomimage/features/random_image/domain/entities/image_url.dart';
import 'package:randomimage/features/random_image/domain/repositories/image_repository.dart';

class GetRandomImage {
  final ImageRepository _repo;
  const GetRandomImage(this._repo);

  Future<Result<ImageUrl>> call() => _repo.getRandomImage();
}

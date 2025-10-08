import 'package:randomimage/features/random_image/data/dto/random_image_dto.dart';
import 'package:randomimage/features/random_image/domain/entities/image_url.dart';

class RandomImageMapper {
  const RandomImageMapper();
  ImageUrl toEntity(RandomImageDto dto) => ImageUrl(Uri.parse(dto.url));
}

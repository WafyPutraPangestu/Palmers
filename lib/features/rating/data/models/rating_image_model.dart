import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_image_entity.dart';

class RatingImageModel extends RatingImageEntity {
  const RatingImageModel({
    required super.id,
    required super.path,
    required super.url,
    required super.order,
  });

  factory RatingImageModel.fromJson(Map<String, dynamic> json) {
    return RatingImageModel(
      id: ProductDetailModel.parseIntSafely(json['id']) ?? 0,
      path: json['path']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      order: ProductDetailModel.parseIntSafely(json['order']) ?? 0,
    );
  }

  RatingImageEntity toEntity() =>
      RatingImageEntity(id: id, path: path, url: url, order: order);
}

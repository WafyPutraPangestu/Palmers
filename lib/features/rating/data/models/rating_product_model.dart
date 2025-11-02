import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_product_entity.dart';

class RatingProductModel extends RatingProductEntity {
  const RatingProductModel({
    required super.id,
    required super.name,
    required super.slug,
    required super.price,
    super.primaryImageUrl,
  });

  factory RatingProductModel.fromJson(Map<String, dynamic> json) {
    String? primaryImageUrl;
    if (json['primary_image'] != null) {
      primaryImageUrl = json['primary_image']['url']?.toString();
    }

    return RatingProductModel(
      id: ProductDetailModel.parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      price: ProductDetailModel.parseDoubleSafely(json['price']) ?? 0.0,
      primaryImageUrl: primaryImageUrl,
    );
  }

  RatingProductEntity toEntity() => RatingProductEntity(
    id: id,
    name: name,
    slug: slug,
    price: price,
    primaryImageUrl: primaryImageUrl,
  );
}

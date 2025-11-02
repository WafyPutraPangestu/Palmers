import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/rating/data/models/rating_image_model.dart';
import 'package:palmers/features/rating/data/models/rating_product_model.dart';
import 'package:palmers/features/rating/data/models/rating_user_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';

class RatingDetailModel extends RatingDetailEntity {
  const RatingDetailModel({
    required super.id,
    required super.rating,
    super.review,
    required super.formattedRating,
    required super.user,
    required super.product,
    required super.images,
    required super.imagesCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory RatingDetailModel.fromJson(Map<String, dynamic> json) {
    final imagesList = json['images'] as List? ?? [];
    final images = imagesList
        .map((item) => RatingImageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return RatingDetailModel(
      id: ProductDetailModel.parseIntSafely(json['id']) ?? 0,
      rating: ProductDetailModel.parseIntSafely(json['rating']) ?? 0,
      review: json['review']?.toString(),
      formattedRating: json['formatted_rating']?.toString() ?? '',
      user: RatingUserModel.fromJson(json['user'] ?? {}),
      product: RatingProductModel.fromJson(json['product'] ?? {}),
      images: images,
      imagesCount: ProductDetailModel.parseIntSafely(json['images_count']) ?? 0,
      createdAt: ProductDetailModel.parseDateTimeSafely(json['created_at']),
      updatedAt: ProductDetailModel.parseDateTimeSafely(json['updated_at']),
    );
  }

  RatingDetailEntity toEntity() => RatingDetailEntity(
    id: id,
    rating: rating,
    review: review,
    formattedRating: formattedRating,
    user: (user as RatingUserModel).toEntity(),
    product: (product as RatingProductModel).toEntity(),
    images: images
        .map((image) => (image as RatingImageModel).toEntity())
        .toList(),
    imagesCount: imagesCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

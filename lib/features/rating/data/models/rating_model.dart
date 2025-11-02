import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/products/data/models/product_model.dart';
import 'package:palmers/features/rating/data/models/rating_image_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

class RatingModel extends RatingEntity {
  const RatingModel({
    required super.id,
    required super.rating,
    super.review,
    required super.formattedRating,
    super.user,
    required super.images,
    required super.imagesCount,
    required super.createdAt,
    required super.product,
    required super.updatedAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    final imagesList = json['images'] as List? ?? [];
    final images = imagesList
        .map((item) => RatingImageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return RatingModel(
      id: ProductDetailModel.parseIntSafely(json['id']) ?? 0,
      rating: ProductDetailModel.parseIntSafely(json['rating']) ?? 0,
      review: json['review']?.toString(),
      formattedRating: json['formatted_rating']?.toString() ?? '',
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      images: images,
      product: json['product'] != null
          ? ProductModel.fromJson(json['product'])
          : null,
      imagesCount: ProductDetailModel.parseIntSafely(json['images_count']) ?? 0,
      createdAt: ProductDetailModel.parseDateTimeSafely(json['created_at']),
      updatedAt: ProductDetailModel.parseDateTimeSafely(json['updated_at']),
    );
  }

  RatingEntity toEntity() => RatingEntity(
    id: id,
    rating: rating,
    review: review,
    formattedRating: formattedRating,
    user: (user as UserModel?)?.toEntity(),
    images: images
        .map((image) => (image as RatingImageModel).toEntity())
        .toList(),
    product: product != null ? (product as ProductModel).toEntity() : null,
    imagesCount: imagesCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

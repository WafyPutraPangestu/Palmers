import 'package:palmers/features/category/data/models/category_model.dart';
import 'package:palmers/features/products/data/models/product_image_model.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import 'package:palmers/features/rating/data/models/rating_model.dart';

class ProductDetailModel extends ProductDetailEntity {
  const ProductDetailModel({
    required super.id,
    required super.name,
    required super.slug,
    super.description,
    required super.price,
    super.discountPrice,
    required super.finalPrice,
    required super.stock,
    required super.isActive,
    super.category,
    required super.images,
    required super.averageRating,
    required super.ratingCount,
    required super.ratingStats,
    required super.ratings,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    final imagesList = json['images'] as List? ?? [];
    final images = imagesList
        .map((item) => ProductImageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    final ratingsList = json['ratings'] as List? ?? [];
    final ratings = ratingsList
        .map((item) => RatingModel.fromJson(item as Map<String, dynamic>))
        .toList();
    final ratingStatsList = json['rating_stats'] as List? ?? [];
    final ratingStats = ratingStatsList
        .map((e) => parseIntSafely(e) ?? 0)
        .toList();

    return ProductDetailModel(
      id: parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      price: parseDoubleSafely(json['price']) ?? 0.0,
      discountPrice: parseDoubleSafely(json['discount_price']),
      finalPrice: parseDoubleSafely(json['final_price']) ?? 0.0,
      stock: parseIntSafely(json['stock']) ?? 0,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
      images: images,
      averageRating: parseDoubleSafely(json['average_rating']) ?? 0.0,
      ratingCount: parseIntSafely(json['rating_count']) ?? 0,
      ratingStats: ratingStats,
      ratings: ratings,
      createdAt: parseDateTimeSafely(json['created_at']),
      updatedAt: parseDateTimeSafely(json['updated_at']),
    );
  }

  static int? parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? parseDoubleSafely(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime parseDateTimeSafely(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  ProductDetailEntity toEntity() => ProductDetailEntity(
    id: id,
    name: name,
    slug: slug,
    description: description,
    price: price,
    discountPrice: discountPrice,
    finalPrice: finalPrice,
    stock: stock,
    isActive: isActive,
    category: (category as CategoryModel?)?.toEntity(),
    images: images
        .map((image) => (image as ProductImageModel).toEntity())
        .toList(),
    averageRating: averageRating,
    ratingCount: ratingCount,
    ratingStats: ratingStats,
    ratings: ratings
        .map((rating) => (rating as RatingModel).toEntity())
        .toList(),
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

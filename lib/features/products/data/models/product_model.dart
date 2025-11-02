import 'package:palmers/features/category/data/models/category_model.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'product_image_model.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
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
    super.primaryImage,
    required super.averageRating,
    required super.ratingCount,
    required super.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final imagesList = json['images'] as List? ?? [];
    final images = imagesList
        .map((item) => ProductImageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    ProductImageModel? primaryImage;
    if (json['primary_image'] != null) {
      primaryImage = ProductImageModel.fromJson(json['primary_image']);
    }

    return ProductModel(
      id: _parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      price: _parseDoubleSafely(json['price']) ?? 0.0,
      discountPrice: _parseDoubleSafely(json['discount_price']),
      finalPrice: _parseDoubleSafely(json['final_price']) ?? 0.0,
      stock: _parseIntSafely(json['stock']) ?? 0,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
      images: images,
      primaryImage: primaryImage,
      averageRating: _parseDoubleSafely(json['average_rating']) ?? 0.0,
      ratingCount: _parseIntSafely(json['rating_count']) ?? 0,
      createdAt: _parseDateTimeSafely(json['created_at']),
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _parseDoubleSafely(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime _parseDateTimeSafely(dynamic value) {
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'final_price': finalPrice,
      'stock': stock,
      'is_active': isActive,
      'category': category != null
          ? (category as CategoryModel).toJson()
          : null,
      'images': images
          .map((image) => (image as ProductImageModel).toJson())
          .toList(),
      'primary_image': primaryImage != null
          ? (primaryImage as ProductImageModel).toJson()
          : null,
      'average_rating': averageRating,
      'rating_count': ratingCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ProductEntity toEntity() => ProductEntity(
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
    primaryImage: (primaryImage as ProductImageModel?)?.toEntity(),
    averageRating: averageRating,
    ratingCount: ratingCount,
    createdAt: createdAt,
  );
}

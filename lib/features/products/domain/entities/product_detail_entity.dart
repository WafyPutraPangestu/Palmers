import 'package:equatable/equatable.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';
import 'package:palmers/features/products/domain/entities/product_image_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

class ProductDetailEntity extends Equatable {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final double price;
  final double? discountPrice;
  final double finalPrice;
  final int stock;
  final bool isActive;
  final CategoryEntity? category;
  final List<ProductImageEntity> images;
  final double averageRating;
  final int ratingCount;
  final List<int> ratingStats;
  final List<RatingEntity> ratings;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductDetailEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.price,
    this.discountPrice,
    required this.finalPrice,
    required this.stock,
    required this.isActive,
    this.category,
    required this.images,
    required this.averageRating,
    required this.ratingCount,
    required this.ratingStats,
    required this.ratings,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get discountPercentage {
    if (!hasDiscount) return 0.0;
    return ((price - discountPrice!) / price * 100);
  }

  bool get isInStock => stock > 0;

  ProductImageEntity? get primaryImage {
    if (images.isEmpty) return null;
    return images.first;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    description,
    price,
    discountPrice,
    finalPrice,
    stock,
    isActive,
    category,
    images,
    averageRating,
    ratingCount,
    ratingStats,
    ratings,
    createdAt,
    updatedAt,
  ];
}

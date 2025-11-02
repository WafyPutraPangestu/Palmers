import 'package:equatable/equatable.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';
import 'product_image_entity.dart';

class ProductEntity extends Equatable {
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
  final ProductImageEntity? primaryImage;
  final double averageRating;
  final int ratingCount;
  final DateTime createdAt;

  const ProductEntity({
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
    this.primaryImage,
    required this.averageRating,
    required this.ratingCount,
    required this.createdAt,
  });

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get discountPercentage {
    if (!hasDiscount) return 0.0;
    return ((price - discountPrice!) / price * 100);
  }

  bool get isInStock => stock > 0;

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
    primaryImage,
    averageRating,
    ratingCount,
    createdAt,
  ];
}

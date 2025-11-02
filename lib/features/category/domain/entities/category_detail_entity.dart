import 'package:equatable/equatable.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

class CategoryDetailEntity extends Equatable {
  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int productsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ProductEntity> products;
  final PaginationMeta? pagination;

  const CategoryDetailEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    required this.productsCount,
    required this.createdAt,
    required this.updatedAt,
    required this.products,
    this.pagination,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    imageUrl,
    productsCount,
    createdAt,
    updatedAt,
    products,
    pagination,
  ];
}

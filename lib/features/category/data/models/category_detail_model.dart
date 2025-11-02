import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/products/data/models/product_model.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

import '../../domain/entities/category_detail_entity.dart';

class CategoryDetailModel extends CategoryDetailEntity {
  const CategoryDetailModel({
    required super.id,
    required super.name,
    required super.slug,
    super.imageUrl,
    required super.productsCount,
    required super.createdAt,
    required super.updatedAt,
    required super.products,
    super.pagination,
  });

  factory CategoryDetailModel.fromJson(Map<String, dynamic> json) {
    final productsList = json['products'] as List? ?? [];
    final products = productsList
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .cast<ProductEntity>()
        .toList();

    PaginationMeta? pagination;
    if (json['pagination'] != null) {
      pagination = PaginationMeta.fromJson(json['pagination']);
    }

    return CategoryDetailModel(
      id: _parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      productsCount: _parseIntSafely(json['products_count']) ?? 0,
      createdAt: _parseDateTimeSafely(json['created_at']),
      updatedAt: _parseDateTimeSafely(json['updated_at']),
      products: products,
      pagination: pagination,
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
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
      'image_url': imageUrl,
      'products_count': productsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'products': products
          .map((product) => (product as ProductModel).toJson())
          .toList(),
      if (pagination != null)
        'pagination': {
          'has_next_page': pagination!.hasNextPage,
          'next_cursor': pagination!.nextCursor,
          'per_page': pagination!.perPage,
          'current_cursor': pagination!.currentCursor,
        },
    };
  }

  CategoryDetailEntity toEntity() => CategoryDetailEntity(
    id: id,
    name: name,
    slug: slug,
    imageUrl: imageUrl,
    productsCount: productsCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
    products: products,
    pagination: pagination,
  );
}

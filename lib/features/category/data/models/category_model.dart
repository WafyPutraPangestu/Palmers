import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.slug,
    super.imageUrl,
    required super.productsCount,
    required super.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _parseIntSafely(json['id']) ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      productsCount: _parseIntSafely(json['products_count']) ?? 0,
      createdAt: _parseDateTimeSafely(json['created_at']),
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is String) {
      return int.tryParse(value);
    }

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
    };
  }

  CategoryEntity toEntity() => CategoryEntity(
    id: id,
    name: name,
    slug: slug,
    imageUrl: imageUrl,
    productsCount: productsCount,
    createdAt: createdAt,
  );
}

import 'package:palmers/features/products/domain/entities/product_image_entity.dart';

class ProductImageModel extends ProductImageEntity {
  const ProductImageModel({
    required super.id,
    required super.path,
    required super.url,
    required super.order,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: _parseIntSafely(json['id']) ?? 0,
      path: json['path']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      order: _parseIntSafely(json['order']) ?? 0,
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'path': path, 'url': url, 'order': order};
  }

  ProductImageEntity toEntity() =>
      ProductImageEntity(id: id, path: path, url: url, order: order);
}

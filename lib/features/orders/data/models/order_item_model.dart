// lib/features/orders/data/models/order_item_model.dart
import 'package:palmers/features/orders/domain/entities/order_item_entity.dart';
import 'package:palmers/features/products/data/models/product_model.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.productPrice,
    required super.quantity,
    required super.total,
    super.product,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: _parseIntSafely(json['id']) ?? 0,
      productId: _parseIntSafely(json['product_id']) ?? 0,
      productName: json['product_name']?.toString() ?? '',
      productPrice: _parseDoubleSafely(json['product_price']) ?? 0.0,
      quantity: _parseIntSafely(json['quantity']) ?? 0,
      total: _parseDoubleSafely(json['total']) ?? 0.0,
      product: json['product'] != null
          ? ProductModel.fromJson(json['product'])
          : null,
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'product_price': productPrice,
      'quantity': quantity,
      'total': total,
      'product': product != null ? (product as ProductModel).toJson() : null,
    };
  }

  OrderItemEntity toEntity() => OrderItemEntity(
    id: id,
    productId: productId,
    productName: productName,
    productPrice: productPrice,
    quantity: quantity,
    total: total,
    product: (product as ProductModel?)?.toEntity(),
  );
}

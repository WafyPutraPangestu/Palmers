import 'package:palmers/features/cart/domain/entities/cart_entity.dart';
import 'package:palmers/features/products/data/models/product_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.product,
    required super.quantity,
    required super.price,
    required super.totalPrice,
    required super.createdAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: _parseIntSafely(json['id']) ?? 0,
      product: ProductModel.fromJson(json['product'] ?? {}),
      quantity: _parseIntSafely(json['quantity']) ?? 0,
      price: _parseDoubleSafely(json['price']) ?? 0.0,
      totalPrice: _parseDoubleSafely(json['total_price']) ?? 0.0,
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
      'product': (product as ProductModel).toJson(),
      'quantity': quantity,
      'price': price,
      'total_price': totalPrice,
      'created_at': createdAt.toIso8601String(),
    };
  }

  CartItemEntity toEntity() => CartItemEntity(
    id: id,
    product: (product as ProductModel).toEntity(),
    quantity: quantity,
    price: price,
    totalPrice: totalPrice,
    createdAt: createdAt,
  );
}

class CartSummaryModel extends CartSummaryEntity {
  const CartSummaryModel({
    required super.totalItems,
    required super.totalQuantity,
    required super.totalPrice,
    required super.items,
  });

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List? ?? [];
    final items = itemsList
        .map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return CartSummaryModel(
      totalItems: _parseIntSafely(json['total_items']),
      totalQuantity: _parseIntSafely(json['total_quantity']),
      totalPrice: _parseDoubleSafely(json['total_price']),
      items: items,
    );
  }

  static int _parseIntSafely(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDoubleSafely(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'total_items': totalItems,
      'total_quantity': totalQuantity,
      'total_price': totalPrice,
      'items': items.map((item) => (item as CartItemModel).toJson()).toList(),
    };
  }

  CartSummaryEntity toEntity() => CartSummaryEntity(
    totalItems: totalItems,
    totalQuantity: totalQuantity,
    totalPrice: totalPrice,
    items: items.map((item) => (item as CartItemModel).toEntity()).toList(),
  );
}

import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

class CartItemEntity extends Equatable {
  final int id;
  final ProductEntity product;
  final int quantity;
  final double price;
  final double totalPrice;
  final DateTime createdAt;

  const CartItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    required this.price,
    required this.totalPrice,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    product,
    quantity,
    price,
    totalPrice,
    createdAt,
  ];
}

class CartSummaryEntity extends Equatable {
  final int totalItems;
  final int totalQuantity;
  final double totalPrice;
  final List<CartItemEntity> items;

  const CartSummaryEntity({
    required this.totalItems,
    required this.totalQuantity,
    required this.totalPrice,
    required this.items,
  });

  @override
  List<Object?> get props => [totalItems, totalQuantity, totalPrice, items];
}

extension CartItemEntityExtension on CartItemEntity {
  CartItemEntity copyWith({
    int? id,
    ProductEntity? product,
    int? quantity,
    double? price,
    double? totalPrice,
    DateTime? createdAt,
  }) {
    return CartItemEntity(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      totalPrice:
          totalPrice ??
          (price != null
              ? (quantity ?? this.quantity) * price
              : this.totalPrice),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// lib/features/orders/domain/entities/order_item_entity.dart
import 'package:equatable/equatable.dart';
import '../../../products/domain/entities/product_entity.dart';

class OrderItemEntity extends Equatable {
  final int id;
  final int productId;
  final String productName;
  final double productPrice;
  final int quantity;
  final double total;
  final ProductEntity? product;

  const OrderItemEntity({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.quantity,
    required this.total,
    this.product,
  });

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    productPrice,
    quantity,
    total,
    product,
  ];
}

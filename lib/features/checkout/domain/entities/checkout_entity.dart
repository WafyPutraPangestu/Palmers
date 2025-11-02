import 'package:equatable/equatable.dart';
import '../../../cart/domain/entities/cart_entity.dart';
import '../../../products/domain/entities/product_entity.dart';

class CheckoutItemEntity extends Equatable {
  final int id;
  final ProductEntity product;
  final int quantity;
  final double price;
  final double totalPrice;

  const CheckoutItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  factory CheckoutItemEntity.fromCartItem(CartItemEntity cartItem) {
    return CheckoutItemEntity(
      id: cartItem.id,
      product: cartItem.product,
      quantity: cartItem.quantity,
      price: cartItem.price,
      totalPrice: cartItem.totalPrice,
    );
  }

  @override
  List<Object?> get props => [id, product, quantity, price, totalPrice];
}

class ShippingEntity extends Equatable {
  final double cost;
  final double distanceKm;
  final String formattedCost;

  const ShippingEntity({
    required this.cost,
    required this.distanceKm,
    required this.formattedCost,
  });

  @override
  List<Object?> get props => [cost, distanceKm, formattedCost];
}

class CheckoutSummaryEntity extends Equatable {
  final int totalItems;
  final int totalQuantity;
  final double subtotal;
  final double tax;
  final double totalPrice;

  const CheckoutSummaryEntity({
    required this.totalItems,
    required this.totalQuantity,
    required this.subtotal,
    required this.tax,
    required this.totalPrice,
  });

  @override
  List<Object?> get props => [
    totalItems,
    totalQuantity,
    subtotal,
    tax,
    totalPrice,
  ];
}

class CheckoutResultEntity extends Equatable {
  final int orderId;
  final String orderNumber;
  final String snapToken;
  final String redirectUrl;
  final CheckoutSummaryEntity summary;
  final ShippingEntity shipping;

  const CheckoutResultEntity({
    required this.orderId,
    required this.orderNumber,
    required this.snapToken,
    required this.redirectUrl,
    required this.summary,
    required this.shipping,
  });

  @override
  List<Object?> get props => [
    orderId,
    orderNumber,
    snapToken,
    redirectUrl,
    summary,
    shipping,
  ];
}

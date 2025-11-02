import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../payment/domain/entities/transaction_entity.dart';
import 'order_item_entity.dart';
import 'order_entity.dart';

class OrderDetailEntity extends Equatable {
  final int id;
  final String orderNumber;
  final OrderStatusEntity status;
  final UserEntity user;
  final List<OrderItemEntity> items;
  final TransactionEntity? transaction;
  final double subtotal;
  final double tax;
  final double shippingCost;
  final double total;
  final int totalQuantity;
  final int itemsCount;
  final String? notes;
  final String? shippingAddress;
  final double? distanceKm;
  final String paymentStatus;
  final bool isPaid;
  final bool canBeCancelled;
  final String? snapToken;
  final String? snapUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderDetailEntity({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.user,
    required this.items,
    this.transaction,
    required this.subtotal,
    required this.tax,
    required this.shippingCost,
    required this.total,
    required this.totalQuantity,
    required this.itemsCount,
    this.notes,
    this.shippingAddress,
    this.distanceKm,
    required this.paymentStatus,
    required this.isPaid,
    required this.canBeCancelled,
    this.snapToken,
    this.snapUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    user,
    items,
    transaction,
    subtotal,
    tax,
    shippingCost,
    total,
    totalQuantity,
    itemsCount,
    notes,
    shippingAddress,
    distanceKm,
    paymentStatus,
    isPaid,
    canBeCancelled,
    snapToken,
    snapUrl,
    createdAt,
    updatedAt,
  ];
}

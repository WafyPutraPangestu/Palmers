import 'package:equatable/equatable.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';

class OrderEntity extends Equatable {
  final int id;
  final String orderNumber;
  final OrderStatusEntity status;
  final UserEntity user;
  final double subtotal;
  final double tax;
  final double shippingCost;
  final double total;
  final int totalQuantity;
  final int itemsCount;
  final String paymentStatus;
  final bool isPaid;
  final bool canBeCancelled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderEntity({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.user,
    required this.subtotal,
    required this.tax,
    required this.shippingCost,
    required this.total,
    required this.totalQuantity,
    required this.itemsCount,
    required this.paymentStatus,
    required this.isPaid,
    required this.canBeCancelled,
    required this.createdAt,
    required this.updatedAt,
  });

  OrderEntity copyWith({
    int? id,
    String? orderNumber,
    OrderStatusEntity? status,
    UserEntity? user,
    double? subtotal,
    double? tax,
    double? shippingCost,
    double? total,
    int? totalQuantity,
    int? itemsCount,
    String? paymentStatus,
    bool? isPaid,
    bool? canBeCancelled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
      user: user ?? this.user,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      shippingCost: shippingCost ?? this.shippingCost,
      total: total ?? this.total,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      itemsCount: itemsCount ?? this.itemsCount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      isPaid: isPaid ?? this.isPaid,
      canBeCancelled: canBeCancelled ?? this.canBeCancelled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    user,
    subtotal,
    tax,
    shippingCost,
    total,
    totalQuantity,
    itemsCount,
    paymentStatus,
    isPaid,
    canBeCancelled,
    createdAt,
    updatedAt,
  ];
}

class OrderStatusEntity extends Equatable {
  final String value;
  final String label;
  final String color;

  const OrderStatusEntity({
    required this.value,
    required this.label,
    required this.color,
  });

  OrderStatusEntity copyWith({String? value, String? label, String? color}) {
    return OrderStatusEntity(
      value: value ?? this.value,
      label: label ?? this.label,
      color: color ?? this.color,
    );
  }

  @override
  List<Object?> get props => [value, label, color];
}

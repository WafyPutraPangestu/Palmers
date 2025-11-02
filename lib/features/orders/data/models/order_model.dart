// lib/features/orders/data/models/order_model.dart
import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.orderNumber,
    required super.status,
    required super.user,
    required super.subtotal,
    required super.tax,
    required super.shippingCost,
    required super.total,
    required super.totalQuantity,
    required super.itemsCount,
    required super.paymentStatus,
    required super.isPaid,
    required super.canBeCancelled,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: _parseIntSafely(json['id']) ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      status: OrderStatusModel.fromJson(json['status'] ?? {}),
      user: UserModel.fromJson(json['user'] ?? {}),
      subtotal: _parseDoubleSafely(json['subtotal']) ?? 0.0,
      tax: _parseDoubleSafely(json['tax']) ?? 0.0,
      shippingCost: _parseDoubleSafely(json['shipping_cost']) ?? 0.0,
      total: _parseDoubleSafely(json['total']) ?? 0.0,
      totalQuantity: _parseIntSafely(json['total_quantity']) ?? 0,
      itemsCount: _parseIntSafely(json['items_count']) ?? 0,
      paymentStatus: json['payment_status']?.toString() ?? '',
      isPaid: json['is_paid'] == true || json['is_paid'] == 1,
      canBeCancelled:
          json['can_be_cancelled'] == true || json['can_be_cancelled'] == 1,
      createdAt: _parseDateTimeSafely(json['created_at']),
      updatedAt: _parseDateTimeSafely(json['updated_at']),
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
      'order_number': orderNumber,
      'status': (status as OrderStatusModel).toJson(),
      'user': (user as UserModel).toJson(),
      'subtotal': subtotal,
      'tax': tax,
      'shipping_cost': shippingCost,
      'total': total,
      'total_quantity': totalQuantity,
      'items_count': itemsCount,
      'payment_status': paymentStatus,
      'is_paid': isPaid,
      'can_be_cancelled': canBeCancelled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  OrderEntity toEntity() => OrderEntity(
    id: id,
    orderNumber: orderNumber,
    status: status,
    user: (user as UserModel).toEntity(),
    subtotal: subtotal,
    tax: tax,
    shippingCost: shippingCost,
    total: total,
    totalQuantity: totalQuantity,
    itemsCount: itemsCount,
    paymentStatus: paymentStatus,
    isPaid: isPaid,
    canBeCancelled: canBeCancelled,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

class OrderStatusModel extends OrderStatusEntity {
  const OrderStatusModel({
    required super.value,
    required super.label,
    required super.color,
  });

  factory OrderStatusModel.fromJson(Map<String, dynamic> json) {
    return OrderStatusModel(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      color: json['color']?.toString() ?? '#6b7280',
    );
  }

  Map<String, dynamic> toJson() {
    return {'value': value, 'label': label, 'color': color};
  }

  OrderStatusEntity toEntity() =>
      OrderStatusEntity(value: value, label: label, color: color);
}

// lib/features/orders/data/models/order_detail_model.dart
import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';
import 'package:palmers/features/payment/data/models/transaction_model.dart';
import 'order_item_model.dart';
import 'order_model.dart';

class OrderDetailModel extends OrderDetailEntity {
  const OrderDetailModel({
    required super.id,
    required super.orderNumber,
    required super.status,
    required super.user,
    required super.items,
    super.transaction,
    required super.subtotal,
    required super.tax,
    required super.shippingCost,
    required super.total,
    required super.totalQuantity,
    required super.itemsCount,
    super.notes,
    super.shippingAddress,
    super.distanceKm,
    required super.paymentStatus,
    required super.isPaid,
    required super.canBeCancelled,
    super.snapToken,
    super.snapUrl,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List? ?? [];
    final items = itemsList
        .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return OrderDetailModel(
      id: _parseIntSafely(json['id']) ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      status: OrderStatusModel.fromJson(json['status'] ?? {}),
      user: UserModel.fromJson(json['user'] ?? {}),
      items: items,
      transaction: json['transaction'] != null
          ? TransactionModel.fromJson(json['transaction'])
          : null,
      subtotal: _parseDoubleSafely(json['subtotal']) ?? 0.0,
      tax: _parseDoubleSafely(json['tax']) ?? 0.0,
      shippingCost: _parseDoubleSafely(json['shipping_cost']) ?? 0.0,
      total: _parseDoubleSafely(json['total']) ?? 0.0,
      totalQuantity: _parseIntSafely(json['total_quantity']) ?? 0,
      itemsCount: _parseIntSafely(json['items_count']) ?? 0,
      notes: json['notes']?.toString(),
      shippingAddress: json['shipping_address']?.toString(),
      distanceKm: _parseDoubleSafely(json['distance_km']),
      paymentStatus: json['payment_status']?.toString() ?? '',
      isPaid: json['is_paid'] == true || json['is_paid'] == 1,
      canBeCancelled:
          json['can_be_cancelled'] == true || json['can_be_cancelled'] == 1,
      snapToken: json['snap_token']?.toString(),
      snapUrl: json['snap_url']?.toString(),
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
      'items': items.map((item) => (item as OrderItemModel).toJson()).toList(),
      'transaction': transaction != null
          ? (transaction as TransactionModel).toJson()
          : null,
      'subtotal': subtotal,
      'tax': tax,
      'shipping_cost': shippingCost,
      'total': total,
      'total_quantity': totalQuantity,
      'items_count': itemsCount,
      'notes': notes,
      'shipping_address': shippingAddress,
      'distance_km': distanceKm,
      'payment_status': paymentStatus,
      'is_paid': isPaid,
      'can_be_cancelled': canBeCancelled,
      'snap_token': snapToken,
      'snap_url': snapUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  OrderDetailEntity toEntity() => OrderDetailEntity(
    id: id,
    orderNumber: orderNumber,
    status: status,
    user: (user as UserModel).toEntity(),
    items: items.map((item) => (item as OrderItemModel).toEntity()).toList(),
    transaction: (transaction as TransactionModel?)?.toEntity(),
    subtotal: subtotal,
    tax: tax,
    shippingCost: shippingCost,
    total: total,
    totalQuantity: totalQuantity,
    itemsCount: itemsCount,
    notes: notes,
    shippingAddress: shippingAddress,
    distanceKm: distanceKm,
    paymentStatus: paymentStatus,
    isPaid: isPaid,
    canBeCancelled: canBeCancelled,
    snapToken: snapToken,
    snapUrl: snapUrl,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

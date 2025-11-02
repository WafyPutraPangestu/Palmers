// lib/features/orders/domain/entities/order_tracking_entity.dart
import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';
import 'order_entity.dart';
import 'order_item_entity.dart';

class OrderTrackingEntity extends Equatable {
  final int id;
  final String orderNumber;
  final OrderStatusEntity status;
  final UserEntity user;
  final List<OrderItemEntity> items;
  final double subtotal;
  final double tax;
  final double shippingCost;
  final double total;
  final int totalQuantity;
  final String? notes;
  final String? shippingAddress;
  final double? distanceKm;
  final String paymentStatus;
  final bool isPaid;
  final List<TrackingStepEntity> trackingInfo;
  final String? estimatedDelivery;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderTrackingEntity({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.user,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.shippingCost,
    required this.total,
    required this.totalQuantity,
    this.notes,
    this.shippingAddress,
    this.distanceKm,
    required this.paymentStatus,
    required this.isPaid,
    required this.trackingInfo,
    this.estimatedDelivery,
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
    subtotal,
    tax,
    shippingCost,
    total,
    totalQuantity,
    notes,
    shippingAddress,
    distanceKm,
    paymentStatus,
    isPaid,
    trackingInfo,
    estimatedDelivery,
    createdAt,
    updatedAt,
  ];
}

class TrackingStepEntity extends Equatable {
  final String status;
  final String label;
  final String description;
  final bool completed;
  final bool active;
  final String? timestamp;

  const TrackingStepEntity({
    required this.status,
    required this.label,
    required this.description,
    required this.completed,
    required this.active,
    this.timestamp,
  });

  @override
  List<Object?> get props => [
    status,
    label,
    description,
    completed,
    active,
    timestamp,
  ];
}

class AddressTrackingEntity extends Equatable {
  final int id;
  final String label;
  final String address;
  final String city;
  final String postalCode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const AddressTrackingEntity({
    required this.id,
    required this.label,
    required this.address,
    required this.city,
    required this.postalCode,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [
    id,
    label,
    address,
    city,
    postalCode,
    latitude,
    longitude,
    isDefault,
  ];
}

class LocationEntity extends Equatable {
  final double lat;
  final double lng;

  const LocationEntity({required this.lat, required this.lng});

  @override
  List<Object?> get props => [lat, lng];
}

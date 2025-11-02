// lib/features/orders/data/models/order_tracking_model.dart
import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/orders/domain/entities/order_tracking_entity.dart';
import 'order_item_model.dart';
import 'order_model.dart';

class OrderTrackingModel extends OrderTrackingEntity {
  const OrderTrackingModel({
    required super.id,
    required super.orderNumber,
    required super.status,
    required super.user,
    required super.items,
    required super.subtotal,
    required super.tax,
    required super.shippingCost,
    required super.total,
    required super.totalQuantity,
    super.notes,
    super.shippingAddress,
    super.distanceKm,
    required super.paymentStatus,
    required super.isPaid,
    required super.trackingInfo,
    super.estimatedDelivery,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List? ?? [];
    final items = itemsList
        .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
        .toList();

    final trackingInfoList = json['tracking_info'] as List? ?? [];
    final trackingInfo = trackingInfoList
        .map((step) => TrackingStepModel.fromJson(step as Map<String, dynamic>))
        .toList();

    return OrderTrackingModel(
      id: _parseIntSafely(json['id']) ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      status: OrderStatusModel.fromJson(json['status'] ?? {}),
      user: UserModel.fromJson(json['user'] ?? {}),
      items: items,
      subtotal: _parseDoubleSafely(json['subtotal']) ?? 0.0,
      tax: _parseDoubleSafely(json['tax']) ?? 0.0,
      shippingCost: _parseDoubleSafely(json['shipping_cost']) ?? 0.0,
      total: _parseDoubleSafely(json['total']) ?? 0.0,
      totalQuantity: _parseIntSafely(json['total_quantity']) ?? 0,
      notes: json['notes']?.toString(),
      shippingAddress: json['shipping_address']?.toString(),
      distanceKm: _parseDoubleSafely(json['distance_km']),
      paymentStatus: json['payment_status']?.toString() ?? '',
      isPaid: json['is_paid'] == true || json['is_paid'] == 1,
      trackingInfo: trackingInfo,
      estimatedDelivery: json['estimated_delivery']?.toString(),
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

  OrderTrackingEntity toEntity() => OrderTrackingEntity(
    id: id,
    orderNumber: orderNumber,
    status: status,
    user: (user as UserModel).toEntity(),
    items: items.map((item) => (item as OrderItemModel).toEntity()).toList(),
    subtotal: subtotal,
    tax: tax,
    shippingCost: shippingCost,
    total: total,
    totalQuantity: totalQuantity,
    notes: notes,
    shippingAddress: shippingAddress,
    distanceKm: distanceKm,
    paymentStatus: paymentStatus,
    isPaid: isPaid,
    trackingInfo: trackingInfo,
    estimatedDelivery: estimatedDelivery,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

class TrackingStepModel extends TrackingStepEntity {
  const TrackingStepModel({
    required super.status,
    required super.label,
    required super.description,
    required super.completed,
    required super.active,
    super.timestamp,
  });

  factory TrackingStepModel.fromJson(Map<String, dynamic> json) {
    return TrackingStepModel(
      status: json['status']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      completed: json['completed'] == true || json['completed'] == 1,
      active: json['active'] == true || json['active'] == 1,
      timestamp: json['timestamp']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'label': label,
      'description': description,
      'completed': completed,
      'active': active,
      'timestamp': timestamp,
    };
  }

  TrackingStepEntity toEntity() => TrackingStepEntity(
    status: status,
    label: label,
    description: description,
    completed: completed,
    active: active,
    timestamp: timestamp,
  );
}

class LocationModel extends LocationEntity {
  const LocationModel({required super.lat, required super.lng});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: json['lat'] is double
          ? json['lat']
          : json['lat'] is String
          ? double.tryParse(json['lat']) ?? 0.0
          : json['lat']?.toDouble() ?? 0.0,
      lng: json['lng'] is double
          ? json['lng']
          : json['lng'] is String
          ? double.tryParse(json['lng']) ?? 0.0
          : json['lng']?.toDouble() ?? 0.0,
    );
  }

  LocationEntity toEntity() => LocationEntity(lat: lat, lng: lng);
}

class AddressTrackingModel extends AddressTrackingEntity {
  const AddressTrackingModel({
    required super.id,
    required super.label,
    required super.address,
    required super.city,
    required super.postalCode,
    super.latitude,
    super.longitude,
    required super.isDefault,
  });

  factory AddressTrackingModel.fromJson(Map<String, dynamic> json) {
    return AddressTrackingModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      label: json['label']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      postalCode: json['postal_code']?.toString() ?? '',
      latitude: json['latitude'] is double
          ? json['latitude']
          : json['latitude'] is String
          ? double.tryParse(json['latitude'])
          : null,
      longitude: json['longitude'] is double
          ? json['longitude']
          : json['longitude'] is String
          ? double.tryParse(json['longitude'])
          : null,
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  AddressTrackingEntity toEntity() => AddressTrackingEntity(
    id: id,
    label: label,
    address: address,
    city: city,
    postalCode: postalCode,
    latitude: latitude,
    longitude: longitude,
    isDefault: isDefault,
  );
}

import '../../domain/entities/checkout_entity.dart';

class ShippingModel extends ShippingEntity {
  const ShippingModel({
    required super.cost,
    required super.distanceKm,
    required super.formattedCost,
  });

  factory ShippingModel.fromJson(Map<String, dynamic> json) {
    return ShippingModel(
      cost: _parseDouble(json['cost']),
      distanceKm: _parseDouble(json['distance_km']),
      formattedCost: json['formatted_cost']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cost': cost,
      'distance_km': distanceKm,
      'formatted_cost': formattedCost,
    };
  }

  ShippingEntity toEntity() {
    return ShippingEntity(
      cost: cost,
      distanceKm: distanceKm,
      formattedCost: formattedCost,
    );
  }
}

class CheckoutSummaryModel extends CheckoutSummaryEntity {
  const CheckoutSummaryModel({
    required super.totalItems,
    required super.totalQuantity,
    required super.subtotal,
    required super.tax,
    required super.totalPrice,
  });

  factory CheckoutSummaryModel.fromJson(Map<String, dynamic> json) {
    return CheckoutSummaryModel(
      totalItems: _parseInt(json['total_items']),
      totalQuantity: _parseInt(json['total_quantity']),
      subtotal: _parseDouble(json['subtotal']),
      tax: _parseDouble(json['tax']),
      totalPrice: _parseDouble(json['total_price']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_items': totalItems,
      'total_quantity': totalQuantity,
      'subtotal': subtotal,
      'tax': tax,
      'total_price': totalPrice,
    };
  }

  CheckoutSummaryEntity toEntity() {
    return CheckoutSummaryEntity(
      totalItems: totalItems,
      totalQuantity: totalQuantity,
      subtotal: subtotal,
      tax: tax,
      totalPrice: totalPrice,
    );
  }
}

class CheckoutResultModel extends CheckoutResultEntity {
  const CheckoutResultModel({
    required super.orderId,
    required super.orderNumber,
    required super.snapToken,
    required super.redirectUrl,
    required super.summary,
    required super.shipping,
  });

  factory CheckoutResultModel.fromJson(Map<String, dynamic> json) {
    final orderData = json['order'] as Map<String, dynamic>;

    Map<String, dynamic>? paymentData;
    if (json.containsKey('payment')) {
      paymentData = json['payment'] as Map<String, dynamic>?;
    } else if (orderData.containsKey('payment')) {
      paymentData = orderData['payment'] as Map<String, dynamic>?;
    }

    Map<String, dynamic>? shippingData;
    if (json.containsKey('shipping')) {
      shippingData = json['shipping'] as Map<String, dynamic>?;
    } else if (orderData.containsKey('shipping')) {
      shippingData = orderData['shipping'] as Map<String, dynamic>?;
    }

    double subtotal = 0.0;
    int itemCount = 0;
    int totalQuantity = 0;

    if (orderData.containsKey('items') && orderData['items'] is List) {
      final items = orderData['items'] as List;
      itemCount = items.length;

      for (final item in items) {
        if (item is Map<String, dynamic>) {
          subtotal += _parseDouble(item['total']);
          totalQuantity += _parseInt(item['quantity']);
        }
      }
    }

    if (subtotal == 0.0) {
      subtotal = _parseDouble(orderData['subtotal']);
    }

    if (itemCount == 0) {
      itemCount = _parseInt(orderData['items_count']);
    }

    if (totalQuantity == 0) {
      totalQuantity = _parseInt(orderData['total_quantity']);
    }

    final tax = _parseDouble(orderData['tax']);
    final totalPrice = _parseDouble(orderData['total']);

    return CheckoutResultModel(
      orderId: _parseInt(orderData['id']),
      orderNumber: orderData['order_number']?.toString() ?? '',
      snapToken:
          paymentData?['snap_token']?.toString() ??
          orderData['snap_token']?.toString() ??
          '',
      redirectUrl:
          paymentData?['redirect_url']?.toString() ??
          orderData['redirect_url']?.toString() ??
          '',
      summary: CheckoutSummaryModel(
        totalItems: itemCount,
        totalQuantity: totalQuantity,
        subtotal: subtotal,
        tax: tax,
        totalPrice: totalPrice,
      ),
      shipping: ShippingModel(
        cost: _parseDouble(shippingData?['cost']),
        distanceKm: _parseDouble(shippingData?['distance_km']),
        formattedCost:
            shippingData?['formatted_cost']?.toString() ??
            'Rp ${_parseDouble(shippingData?['cost'])}',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order': {
        'id': orderId,
        'order_number': orderNumber,
        'items_count': summary.totalItems,
        'total_quantity': summary.totalQuantity,
        'subtotal': summary.subtotal,
        'tax': summary.tax,
        'total': summary.totalPrice,
      },
      'payment': {'snap_token': snapToken, 'redirect_url': redirectUrl},
      'shipping': {
        'cost': shipping.cost,
        'distance_km': shipping.distanceKm,
        'formatted_cost': shipping.formattedCost,
      },
    };
  }

  CheckoutResultEntity toEntity() {
    return CheckoutResultEntity(
      orderId: orderId,
      orderNumber: orderNumber,
      snapToken: snapToken,
      redirectUrl: redirectUrl,
      summary: summary,
      shipping: shipping,
    );
  }
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

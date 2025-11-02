import '../../domain/entities/payment_entity.dart';

class PaymentStatusModel {
  final int orderId;
  final String orderStatus;
  final String transactionStatus;
  final String? updatedAt;
  const PaymentStatusModel({
    required this.orderId,
    required this.orderStatus,
    required this.transactionStatus,
    this.updatedAt,
  });
  factory PaymentStatusModel.fromJson(Map<String, dynamic> json) {
    int orderId;
    if (json.containsKey('order') && json['order'] != null) {
      orderId = _parseInt(json['order']['id']) ?? 0;
    } else {
      orderId = _parseInt(json['order_id']) ?? 0;
    }
    return PaymentStatusModel(
      orderId: orderId,
      orderStatus: json['order_status']?.toString() ?? 'pending',
      transactionStatus: json['transaction_status']?.toString() ?? 'pending',
      updatedAt: json['updated_at']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'order_status': orderStatus,
      'transaction_status': transactionStatus,
      'updated_at': updatedAt,
    };
  }

  PaymentStatusEntity toEntity() {
    return PaymentStatusEntity(
      orderId: orderId,
      orderStatus: orderStatus,
      transactionStatus: transactionStatus,
      updatedAt: updatedAt != null ? DateTime.tryParse(updatedAt!) : null,
    );
  }
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

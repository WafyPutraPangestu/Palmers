import 'package:palmers/features/orders/domain/entities/resume_payment_entity.dart';

class ResumePaymentModel {
  final String snapToken;
  final String redirectUrl;
  final int orderId;
  final int transactionId;

  const ResumePaymentModel({
    required this.snapToken,
    required this.redirectUrl,
    required this.orderId,
    required this.transactionId,
  });

  factory ResumePaymentModel.fromJson(Map<String, dynamic> json) {
    return ResumePaymentModel(
      snapToken: json['snap_token']?.toString() ?? '',
      redirectUrl: json['redirect_url']?.toString() ?? '',
      orderId: _parseInt(json['order_id']),
      transactionId: _parseInt(json['transaction_id']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'snap_token': snapToken,
      'redirect_url': redirectUrl,
      'order_id': orderId,
      'transaction_id': transactionId,
    };
  }

  ResumePaymentEntity toEntity() {
    return ResumePaymentEntity(
      snapToken: snapToken,
      redirectUrl: redirectUrl,
      orderId: orderId,
      transactionId: transactionId,
    );
  }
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

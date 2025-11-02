import 'package:equatable/equatable.dart';

class ResumePaymentEntity extends Equatable {
  final String snapToken;
  final String redirectUrl;
  final int orderId;
  final int transactionId;

  const ResumePaymentEntity({
    required this.snapToken,
    required this.redirectUrl,
    required this.orderId,
    required this.transactionId,
  });

  @override
  List<Object?> get props => [snapToken, redirectUrl, orderId, transactionId];

  Map<String, dynamic> get paymentArgs => {
    'order_id': orderId,
    'snap_token': snapToken,
    'redirect_url': redirectUrl,
  };
}

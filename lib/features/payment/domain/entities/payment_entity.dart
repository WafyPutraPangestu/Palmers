import 'package:equatable/equatable.dart';

class PaymentStatusEntity extends Equatable {
  final int orderId;
  final String orderStatus;
  final String transactionStatus;
  final DateTime? updatedAt;

  const PaymentStatusEntity({
    required this.orderId,
    required this.orderStatus,
    required this.transactionStatus,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    orderId,
    orderStatus,
    transactionStatus,
    updatedAt,
  ];
}

class PaymentResultEntity extends Equatable {
  final int orderId;
  final String snapToken;
  final String? redirectUrl;

  const PaymentResultEntity({
    required this.orderId,
    required this.snapToken,
    this.redirectUrl,
  });

  @override
  List<Object?> get props => [orderId, snapToken, redirectUrl];
}

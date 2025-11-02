import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class UpdatePaymentStatusEvent extends PaymentEvent {
  final int orderId;
  final String transactionStatus;
  final Map<String, dynamic>? midtransResult;

  const UpdatePaymentStatusEvent({
    required this.orderId,
    required this.transactionStatus,
    this.midtransResult,
  });

  @override
  List<Object?> get props => [orderId, transactionStatus, midtransResult];
}

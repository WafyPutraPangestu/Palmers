import 'package:equatable/equatable.dart';
import '../../domain/entities/payment_entity.dart';

abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitialState extends PaymentState {}

class PaymentLoadingState extends PaymentState {}

class PaymentStatusUpdatedState extends PaymentState {
  final PaymentStatusEntity paymentStatus;

  const PaymentStatusUpdatedState({required this.paymentStatus});

  @override
  List<Object?> get props => [paymentStatus];
}

class PaymentErrorState extends PaymentState {
  final String message;

  const PaymentErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}

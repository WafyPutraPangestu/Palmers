import 'package:equatable/equatable.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';
import 'package:palmers/features/orders/domain/entities/resume_payment_entity.dart';

abstract class OrderDetailState extends Equatable {
  const OrderDetailState();

  @override
  List<Object?> get props => [];
}

class OrderDetailInitialState extends OrderDetailState {}

class OrderDetailLoadingState extends OrderDetailState {
  final int orderId;

  const OrderDetailLoadingState({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class OrderDetailLoadedState extends OrderDetailState {
  final OrderDetailEntity order;
  final bool isResumingPayment;

  const OrderDetailLoadedState({
    required this.order,
    this.isResumingPayment = false,
  });

  OrderDetailLoadedState copyWith({
    OrderDetailEntity? order,
    bool? isResumingPayment,
  }) {
    return OrderDetailLoadedState(
      order: order ?? this.order,
      isResumingPayment: isResumingPayment ?? this.isResumingPayment,
    );
  }

  @override
  List<Object?> get props => [order, isResumingPayment];
}

class OrderDetailErrorState extends OrderDetailState {
  final String message;

  const OrderDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentResumedState extends OrderDetailState {
  final ResumePaymentEntity paymentData;

  const PaymentResumedState({required this.paymentData});

  @override
  List<Object?> get props => [paymentData];
}

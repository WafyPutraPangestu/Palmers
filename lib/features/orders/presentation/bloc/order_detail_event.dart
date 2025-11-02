import 'package:equatable/equatable.dart';

abstract class OrderDetailEvent extends Equatable {
  const OrderDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrderDetailEvent extends OrderDetailEvent {
  final int orderId;
  final bool refresh;

  const LoadOrderDetailEvent({required this.orderId, this.refresh = false});

  @override
  List<Object?> get props => [orderId, refresh];
}

class RefreshOrderDetailEvent extends OrderDetailEvent {
  final int orderId;

  const RefreshOrderDetailEvent({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class ResumePaymentEvent extends OrderDetailEvent {
  final int orderId;

  const ResumePaymentEvent({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

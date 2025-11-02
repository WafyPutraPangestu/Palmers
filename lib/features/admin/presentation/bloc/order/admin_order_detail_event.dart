import 'package:equatable/equatable.dart';

abstract class AdminOrderDetailEvent extends Equatable {
  const AdminOrderDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrderDetailEvent extends AdminOrderDetailEvent {
  final String orderId;

  const LoadOrderDetailEvent(this.orderId);

  @override
  List<Object> get props => [orderId];
}

class UpdateOrderStatusEvent extends AdminOrderDetailEvent {
  final String orderId;
  final String status;

  const UpdateOrderStatusEvent({required this.orderId, required this.status});

  @override
  List<Object> get props => [orderId, status];
}

import 'package:equatable/equatable.dart';

abstract class OrderTrackingEvent extends Equatable {
  const OrderTrackingEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrderTrackingEvent extends OrderTrackingEvent {
  final int orderId;
  final bool refresh;

  const LoadOrderTrackingEvent({required this.orderId, this.refresh = false});

  @override
  List<Object?> get props => [orderId, refresh];
}

class RefreshOrderTrackingEvent extends OrderTrackingEvent {
  final int orderId;

  const RefreshOrderTrackingEvent({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

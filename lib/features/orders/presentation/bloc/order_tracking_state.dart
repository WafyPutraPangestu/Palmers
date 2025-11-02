import 'package:equatable/equatable.dart';
import 'package:palmers/features/orders/domain/entities/order_tracking_entity.dart';

abstract class OrderTrackingState extends Equatable {
  const OrderTrackingState();

  @override
  List<Object?> get props => [];
}

class OrderTrackingInitialState extends OrderTrackingState {}

class OrderTrackingLoadingState extends OrderTrackingState {
  final int orderId;

  const OrderTrackingLoadingState({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class OrderTrackingLoadedState extends OrderTrackingState {
  final OrderTrackingEntity order;
  final LocationEntity storeLocation;
  final AddressTrackingEntity? userAddress;

  const OrderTrackingLoadedState({
    required this.order,
    required this.storeLocation,
    this.userAddress,
  });

  @override
  List<Object?> get props => [order, storeLocation, userAddress];
}

class OrderTrackingErrorState extends OrderTrackingState {
  final String message;

  const OrderTrackingErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

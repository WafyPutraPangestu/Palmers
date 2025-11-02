import 'package:equatable/equatable.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';

abstract class AdminOrderDetailState extends Equatable {
  const AdminOrderDetailState();

  @override
  List<Object?> get props => [];
}

class AdminOrderDetailInitialState extends AdminOrderDetailState {}

class AdminOrderDetailLoadingState extends AdminOrderDetailState {}

class AdminOrderDetailLoadedState extends AdminOrderDetailState {
  final OrderDetailEntity orderDetail;

  const AdminOrderDetailLoadedState({required this.orderDetail});

  @override
  List<Object?> get props => [orderDetail];
}

class AdminOrderDetailErrorState extends AdminOrderDetailState {
  final String message;

  const AdminOrderDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminOrderDetailActionSuccessState extends AdminOrderDetailState {
  final String message;

  const AdminOrderDetailActionSuccessState({required this.message});

  @override
  List<Object?> get props => [message];
}

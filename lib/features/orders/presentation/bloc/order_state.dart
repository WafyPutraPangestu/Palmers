import 'package:equatable/equatable.dart';
import '../../domain/entities/order_entity.dart';

abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitialState extends OrderState {}

class OrderLoadingState extends OrderState {}

class OrderLoadedState extends OrderState {
  final List<OrderEntity> orders;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;

  const OrderLoadedState({
    required this.orders,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
  });

  OrderLoadedState copyWith({
    List<OrderEntity>? orders,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
  }) {
    return OrderLoadedState(
      orders: orders ?? this.orders,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
    );
  }

  @override
  List<Object?> get props => [orders, hasMore, isLoadingMore, nextCursor];
}

class OrderErrorState extends OrderState {
  final String message;
  final List<OrderEntity>? existingOrders;

  const OrderErrorState(this.message, {this.existingOrders});

  @override
  List<Object?> get props => [message, existingOrders];
}

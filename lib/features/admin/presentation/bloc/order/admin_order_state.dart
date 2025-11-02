import 'package:equatable/equatable.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

abstract class AdminOrderState extends Equatable {
  const AdminOrderState();

  @override
  List<Object?> get props => [];
}

class AdminOrderInitialState extends AdminOrderState {}

class AdminOrderLoadingState extends AdminOrderState {
  const AdminOrderLoadingState();
}

class AdminOrderLoadedState extends AdminOrderState {
  final List<OrderEntity> orders;
  final bool hasMore;
  final bool isLoadingMore;
  final int? nextCursor;
  final String? currentSearch;
  final String? currentStatus;
  final String? currentDateFrom;
  final String? currentDateTo;
  final int? currentUserId;

  const AdminOrderLoadedState({
    required this.orders,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.currentSearch,
    this.currentStatus,
    this.currentDateFrom,
    this.currentDateTo,
    this.currentUserId,
  });

  AdminOrderLoadedState copyWith({
    List<OrderEntity>? orders,
    bool? hasMore,
    bool? isLoadingMore,
    int? nextCursor,
    String? currentSearch,
    String? currentStatus,
    String? currentDateFrom,
    String? currentDateTo,
    int? currentUserId,
  }) {
    return AdminOrderLoadedState(
      orders: orders ?? this.orders,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      currentSearch: currentSearch ?? this.currentSearch,
      currentStatus: currentStatus ?? this.currentStatus,
      currentDateFrom: currentDateFrom ?? this.currentDateFrom,
      currentDateTo: currentDateTo ?? this.currentDateTo,
      currentUserId: currentUserId ?? this.currentUserId,
    );
  }

  @override
  List<Object?> get props => [
    orders,
    hasMore,
    isLoadingMore,
    nextCursor,
    currentSearch,
    currentStatus,
    currentDateFrom,
    currentDateTo,
    currentUserId,
  ];
}

class AdminOrderErrorState extends AdminOrderState {
  final String message;
  final List<OrderEntity>? existingOrders;

  const AdminOrderErrorState(this.message, {this.existingOrders});

  @override
  List<Object?> get props => [message, existingOrders];
}

class AdminOrderActionSuccessState extends AdminOrderState {
  final String message;

  const AdminOrderActionSuccessState({required this.message});

  @override
  List<Object?> get props => [message];
}

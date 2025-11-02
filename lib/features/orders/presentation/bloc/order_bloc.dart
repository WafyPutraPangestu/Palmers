import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_orders_use_case.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetOrdersUseCase getOrdersUseCase;

  OrderBloc({required this.getOrdersUseCase}) : super(OrderInitialState()) {
    on<LoadOrdersEvent>(_onLoadOrders);
    on<LoadMoreOrdersEvent>(_onLoadMoreOrders);
    on<RefreshOrdersEvent>(_onRefreshOrders);
  }

  Future<void> _onLoadOrders(
    LoadOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    if (event.refresh || state is OrderInitialState) {
      emit(OrderLoadingState());
    }

    final result = await getOrdersUseCase(
      GetOrdersParams(
        cursor: event.refresh
            ? null
            : (state is OrderLoadedState
                  ? (state as OrderLoadedState).nextCursor
                  : null),
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is OrderLoadedState
            ? state as OrderLoadedState
            : null;
        emit(
          OrderErrorState(
            failure.message,
            existingOrders: existingData?.orders,
          ),
        );
      },
      (orders) {
        if (event.refresh || state is OrderInitialState) {
          emit(
            OrderLoadedState(
              orders: orders,
              hasMore: orders.length >= 15,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
            ),
          );
        } else if (state is OrderLoadedState) {
          final currentState = state as OrderLoadedState;
          final updatedOrders = [...currentState.orders, ...orders];
          emit(
            currentState.copyWith(
              orders: updatedOrders,
              hasMore: orders.length >= 15,
              isLoadingMore: false,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreOrders(
    LoadMoreOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    if (state is OrderLoadedState) {
      final currentState = state as OrderLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getOrdersUseCase(
        GetOrdersParams(cursor: currentState.nextCursor),
      );

      result.fold(
        (failure) {
          emit(
            OrderErrorState(
              failure.message,
              existingOrders: currentState.orders,
            ),
          );
        },
        (orders) {
          final updatedOrders = [...currentState.orders, ...orders];

          emit(
            currentState.copyWith(
              orders: updatedOrders,
              hasMore: orders.length >= 15,
              isLoadingMore: false,
              nextCursor: orders.isNotEmpty ? orders.last.id : null,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshOrders(
    RefreshOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderInitialState());
    add(const LoadOrdersEvent(refresh: true));
  }
}

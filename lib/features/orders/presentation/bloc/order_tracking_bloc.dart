import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/orders/domain/usecases/get_order_tracking_use_case.dart';
import 'package:palmers/features/orders/presentation/bloc/order_tracking_event.dart';
import 'package:palmers/features/orders/presentation/bloc/order_tracking_state.dart';

class OrderTrackingBloc extends Bloc<OrderTrackingEvent, OrderTrackingState> {
  final GetOrderTrackingUseCase getOrderTrackingUseCase;

  OrderTrackingBloc({required this.getOrderTrackingUseCase})
    : super(OrderTrackingInitialState()) {
    on<LoadOrderTrackingEvent>(_onLoadOrderTracking);
    on<RefreshOrderTrackingEvent>(_onRefreshOrderTracking);
  }

  Future<void> _onLoadOrderTracking(
    LoadOrderTrackingEvent event,
    Emitter<OrderTrackingState> emit,
  ) async {
    if (event.refresh || state is OrderTrackingInitialState) {
      emit(OrderTrackingLoadingState(orderId: event.orderId));
    }

    final result = await getOrderTrackingUseCase(
      GetOrderTrackingParams(orderId: event.orderId),
    );

    result.fold(
      (failure) => emit(OrderTrackingErrorState(failure.message)),
      (trackingData) => emit(
        OrderTrackingLoadedState(
          order: trackingData.order,
          storeLocation: trackingData.storeLocation,
          userAddress: trackingData.userAddress,
        ),
      ),
    );
  }

  Future<void> _onRefreshOrderTracking(
    RefreshOrderTrackingEvent event,
    Emitter<OrderTrackingState> emit,
  ) async {
    emit(OrderTrackingInitialState());
    add(LoadOrderTrackingEvent(orderId: event.orderId, refresh: true));
  }
}

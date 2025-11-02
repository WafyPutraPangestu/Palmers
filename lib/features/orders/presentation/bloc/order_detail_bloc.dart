import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/orders/domain/usecases/get_order_detail_use_case.dart';
import 'package:palmers/features/orders/domain/usecases/resume_payment_use_case.dart';
import 'package:palmers/features/orders/presentation/bloc/order_detail_event.dart';
import 'package:palmers/features/orders/presentation/bloc/order_detail_state.dart';

class OrderDetailBloc extends Bloc<OrderDetailEvent, OrderDetailState> {
  final GetOrderDetailUseCase getOrderDetailUseCase;
  final ResumePaymentUseCase resumePaymentUseCase;

  OrderDetailBloc({
    required this.getOrderDetailUseCase,
    required this.resumePaymentUseCase,
  }) : super(OrderDetailInitialState()) {
    on<LoadOrderDetailEvent>(_onLoadOrderDetail);
    on<RefreshOrderDetailEvent>(_onRefreshOrderDetail);
    on<ResumePaymentEvent>(_onResumePayment);
  }

  Future<void> _onLoadOrderDetail(
    LoadOrderDetailEvent event,
    Emitter<OrderDetailState> emit,
  ) async {
    if (event.refresh || state is OrderDetailInitialState) {
      emit(OrderDetailLoadingState(orderId: event.orderId));
    }

    final result = await getOrderDetailUseCase(
      GetOrderDetailParams(orderId: event.orderId),
    );

    result.fold(
      (failure) => emit(OrderDetailErrorState(failure.message)),
      (order) => emit(OrderDetailLoadedState(order: order)),
    );
  }

  Future<void> _onRefreshOrderDetail(
    RefreshOrderDetailEvent event,
    Emitter<OrderDetailState> emit,
  ) async {
    emit(OrderDetailInitialState());
    add(LoadOrderDetailEvent(orderId: event.orderId, refresh: true));
  }

  Future<void> _onResumePayment(
    ResumePaymentEvent event,
    Emitter<OrderDetailState> emit,
  ) async {
    if (state is OrderDetailLoadedState) {
      final currentState = state as OrderDetailLoadedState;
      emit(currentState.copyWith(isResumingPayment: true));

      final result = await resumePaymentUseCase(
        ResumePaymentParams(orderId: event.orderId),
      );

      result.fold(
        (failure) {
          emit(currentState.copyWith(isResumingPayment: false));
          emit(OrderDetailErrorState(failure.message));
        },
        (paymentData) {
          emit(currentState.copyWith(isResumingPayment: false));
          emit(PaymentResumedState(paymentData: paymentData));
        },
      );
    }
  }
}

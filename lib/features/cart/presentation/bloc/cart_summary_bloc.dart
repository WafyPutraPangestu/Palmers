import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/cart/domain/usecases/get_cart_summary_use_case.dart';
import '../../../../../core/usecase/usecase.dart';
import 'cart_summary_event.dart';
import 'cart_summary_state.dart';

class CartSummaryBloc extends Bloc<CartSummaryEvent, CartSummaryState> {
  final GetCartSummaryUseCase getCartSummaryUseCase;

  CartSummaryBloc({required this.getCartSummaryUseCase})
    : super(CartSummaryInitialState()) {
    on<LoadCartSummaryEvent>(_onLoadCartSummary);
    on<RefreshCartSummaryEvent>(_onRefreshCartSummary);
  }

  Future<void> _onLoadCartSummary(
    LoadCartSummaryEvent event,
    Emitter<CartSummaryState> emit,
  ) async {
    if (event.refresh || state is CartSummaryInitialState) {
      emit(CartSummaryLoadingState());
    }

    final result = await getCartSummaryUseCase(NoParams());

    if (!emit.isDone) {
      result.fold(
        (failure) {
          if (state is CartSummaryLoadedState) {
            final currentState = state as CartSummaryLoadedState;
            emit(
              CartSummaryErrorState(
                failure.message,
                existingSummary: currentState.summary,
              ),
            );
          } else {
            emit(CartSummaryErrorState(failure.message));
          }
        },
        (summary) {
          emit(CartSummaryLoadedState(summary: summary));
        },
      );
    }
  }

  Future<void> _onRefreshCartSummary(
    RefreshCartSummaryEvent event,
    Emitter<CartSummaryState> emit,
  ) async {
    add(LoadCartSummaryEvent(refresh: true));
  }
}

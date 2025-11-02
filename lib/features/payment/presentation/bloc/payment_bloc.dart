import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/update_payment_status_use_case.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final UpdatePaymentStatusUseCase updatePaymentStatusUseCase;

  PaymentBloc({required this.updatePaymentStatusUseCase})
    : super(PaymentInitialState()) {
    on<UpdatePaymentStatusEvent>(_onUpdatePaymentStatus);
  }

  Future<void> _onUpdatePaymentStatus(
    UpdatePaymentStatusEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentLoadingState());

    final result = await updatePaymentStatusUseCase(
      UpdatePaymentStatusParams(
        orderId: event.orderId,
        transactionStatus: event.transactionStatus,
        midtransResult: event.midtransResult,
      ),
    );

    result.fold(
      (failure) {
        emit(PaymentErrorState(message: failure.message));
      },
      (paymentStatus) {
        emit(PaymentStatusUpdatedState(paymentStatus: paymentStatus));
      },
    );
  }
}

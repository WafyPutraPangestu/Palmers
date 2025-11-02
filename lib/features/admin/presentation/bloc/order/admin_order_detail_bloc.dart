import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/usecases/order/get_admin_order_by_id_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/update_order_status_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_state.dart';
import 'admin_order_detail_event.dart';

class AdminOrderDetailBloc
    extends Bloc<AdminOrderDetailEvent, AdminOrderDetailState> {
  final GetAdminOrderByIdUseCase getAdminOrderByIdUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  AdminOrderDetailBloc({
    required this.getAdminOrderByIdUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(AdminOrderDetailInitialState()) {
    on<LoadOrderDetailEvent>(_onLoadOrderDetail);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);
  }

  Future<void> _onLoadOrderDetail(
    LoadOrderDetailEvent event,
    Emitter<AdminOrderDetailState> emit,
  ) async {
    emit(AdminOrderDetailLoadingState());

    final result = await getAdminOrderByIdUseCase(
      GetAdminOrderByIdParams(id: event.orderId),
    );

    result.fold(
      (failure) => emit(AdminOrderDetailErrorState(failure.message)),
      (orderDetail) =>
          emit(AdminOrderDetailLoadedState(orderDetail: orderDetail)),
    );
  }

  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatusEvent event,
    Emitter<AdminOrderDetailState> emit,
  ) async {
    emit(AdminOrderDetailLoadingState());

    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(id: event.orderId, status: event.status),
    );

    result.fold(
      (failure) => emit(AdminOrderDetailErrorState(failure.message)),
      (updatedOrder) {
        emit(
          const AdminOrderDetailActionSuccessState(
            message: 'Status pesanan berhasil diperbarui',
          ),
        );
        emit(AdminOrderDetailLoadedState(orderDetail: updatedOrder));
      },
    );
  }
}

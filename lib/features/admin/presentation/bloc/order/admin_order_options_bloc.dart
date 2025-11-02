import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_state.dart';
import 'admin_order_options_event.dart';

class AdminOrderOptionsBloc
    extends Bloc<AdminOrderOptionsEvent, AdminOrderOptionsState> {
  final AdminOrderRepository adminOrderRepository;

  AdminOrderOptionsBloc({required this.adminOrderRepository})
    : super(AdminOrderOptionsInitialState()) {
    on<LoadStatusOptionsEvent>(_onLoadStatusOptions);
    on<LoadUserOptionsEvent>(_onLoadUserOptions);
    on<LoadAllOptionsEvent>(_onLoadAllOptions);
  }

  Future<void> _onLoadStatusOptions(
    LoadStatusOptionsEvent event,
    Emitter<AdminOrderOptionsState> emit,
  ) async {
    emit(AdminOrderOptionsLoadingState());

    final result = await adminOrderRepository.getStatusOptions();

    result.fold(
      (failure) => emit(AdminOrderOptionsErrorState(failure.message)),
      (statusOptions) =>
          emit(AdminOrderOptionsLoadedState(statusOptions: statusOptions)),
    );
  }

  Future<void> _onLoadUserOptions(
    LoadUserOptionsEvent event,
    Emitter<AdminOrderOptionsState> emit,
  ) async {
    emit(AdminOrderOptionsLoadingState());

    final result = await adminOrderRepository.getUserOptions();

    result.fold(
      (failure) => emit(AdminOrderOptionsErrorState(failure.message)),
      (userOptions) =>
          emit(AdminOrderOptionsLoadedState(userOptions: userOptions)),
    );
  }

  Future<void> _onLoadAllOptions(
    LoadAllOptionsEvent event,
    Emitter<AdminOrderOptionsState> emit,
  ) async {
    emit(AdminOrderOptionsLoadingState());

    final statusResult = await adminOrderRepository.getStatusOptions();
    final userResult = await adminOrderRepository.getUserOptions();

    if (statusResult.isLeft() || userResult.isLeft()) {
      final error = statusResult.isLeft()
          ? statusResult.fold((l) => l.message, (r) => '')
          : userResult.fold((l) => l.message, (r) => '');
      emit(AdminOrderOptionsErrorState(error));
      return;
    }

    final statusOptions = statusResult.fold(
      (l) => <Map<String, dynamic>>[],
      (r) => r,
    );
    final userOptions = userResult.fold(
      (l) => <Map<String, dynamic>>[],
      (r) => r,
    );

    emit(
      AdminOrderOptionsLoadedState(
        statusOptions: statusOptions,
        userOptions: userOptions,
      ),
    );
  }
}

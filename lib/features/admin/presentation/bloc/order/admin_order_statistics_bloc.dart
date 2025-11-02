import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'admin_order_statistics_event.dart';
import 'admin_order_statistics_state.dart';

class AdminOrderStatisticsBloc
    extends Bloc<AdminOrderStatisticsEvent, AdminOrderStatisticsState> {
  final AdminOrderRepository adminOrderRepository;

  AdminOrderStatisticsBloc({required this.adminOrderRepository})
    : super(AdminOrderStatisticsInitialState()) {
    on<LoadOrderStatisticsEvent>(_onLoadOrderStatistics);
    on<RefreshOrderStatisticsEvent>(_onRefreshOrderStatistics);
  }

  Future<void> _onLoadOrderStatistics(
    LoadOrderStatisticsEvent event,
    Emitter<AdminOrderStatisticsState> emit,
  ) async {
    emit(AdminOrderStatisticsLoadingState());

    final result = await adminOrderRepository.getOrderStatistics();

    result.fold(
      (failure) => emit(AdminOrderStatisticsErrorState(failure.message)),
      (statistics) =>
          emit(AdminOrderStatisticsLoadedState(statistics: statistics)),
    );
  }

  Future<void> _onRefreshOrderStatistics(
    RefreshOrderStatisticsEvent event,
    Emitter<AdminOrderStatisticsState> emit,
  ) async {
    emit(AdminOrderStatisticsLoadingState());

    final result = await adminOrderRepository.getOrderStatistics();

    result.fold(
      (failure) => emit(AdminOrderStatisticsErrorState(failure.message)),
      (statistics) =>
          emit(AdminOrderStatisticsLoadedState(statistics: statistics)),
    );
  }
}

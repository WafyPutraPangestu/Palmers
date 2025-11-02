// lib/features/admin/presentation/bloc/order/admin_order_options_state.dart
import 'package:equatable/equatable.dart';

abstract class AdminOrderOptionsState extends Equatable {
  const AdminOrderOptionsState();

  @override
  List<Object?> get props => [];
}

class AdminOrderOptionsInitialState extends AdminOrderOptionsState {}

class AdminOrderOptionsLoadingState extends AdminOrderOptionsState {}

class AdminOrderOptionsLoadedState extends AdminOrderOptionsState {
  final List<Map<String, dynamic>>? statusOptions;
  final List<Map<String, dynamic>>? userOptions;

  const AdminOrderOptionsLoadedState({this.statusOptions, this.userOptions});

  @override
  List<Object?> get props => [statusOptions, userOptions];
}

class AdminOrderOptionsErrorState extends AdminOrderOptionsState {
  final String message;

  const AdminOrderOptionsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

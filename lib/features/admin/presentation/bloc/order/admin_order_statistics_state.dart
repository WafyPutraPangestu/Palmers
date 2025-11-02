import 'package:equatable/equatable.dart';

abstract class AdminOrderStatisticsState extends Equatable {
  const AdminOrderStatisticsState();

  @override
  List<Object?> get props => [];
}

class AdminOrderStatisticsInitialState extends AdminOrderStatisticsState {}

class AdminOrderStatisticsLoadingState extends AdminOrderStatisticsState {}

class AdminOrderStatisticsLoadedState extends AdminOrderStatisticsState {
  final Map<String, dynamic> statistics;

  const AdminOrderStatisticsLoadedState({required this.statistics});

  @override
  List<Object?> get props => [statistics];
}

class AdminOrderStatisticsErrorState extends AdminOrderStatisticsState {
  final String message;

  const AdminOrderStatisticsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

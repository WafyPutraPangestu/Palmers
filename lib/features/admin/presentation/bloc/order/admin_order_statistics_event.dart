import 'package:equatable/equatable.dart';

abstract class AdminOrderStatisticsEvent extends Equatable {
  const AdminOrderStatisticsEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrderStatisticsEvent extends AdminOrderStatisticsEvent {}

class RefreshOrderStatisticsEvent extends AdminOrderStatisticsEvent {}

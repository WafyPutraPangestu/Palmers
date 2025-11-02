import 'package:equatable/equatable.dart';

abstract class AdminOrderEvent extends Equatable {
  const AdminOrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadAdminOrdersEvent extends AdminOrderEvent {
  final bool refresh;
  final String? search;
  final String? status;
  final String? dateFrom;
  final String? dateTo;
  final int? userId;

  const LoadAdminOrdersEvent({
    this.refresh = false,
    this.search,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.userId,
  });

  @override
  List<Object?> get props => [
    refresh,
    search,
    status,
    dateFrom,
    dateTo,
    userId,
  ];
}

class LoadMoreAdminOrdersEvent extends AdminOrderEvent {}

class RefreshAdminOrdersEvent extends AdminOrderEvent {
  final String? search;
  final String? status;
  final String? dateFrom;
  final String? dateTo;
  final int? userId;

  const RefreshAdminOrdersEvent({
    this.search,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.userId,
  });

  @override
  List<Object?> get props => [search, status, dateFrom, dateTo, userId];
}

class ExportOrdersPdfEvent extends AdminOrderEvent {
  final Map<String, dynamic> filters;

  const ExportOrdersPdfEvent(this.filters);

  @override
  List<Object> get props => [filters];
}

class UpdateOrderStatusInListEvent extends AdminOrderEvent {
  final String orderId;
  final String status;

  const UpdateOrderStatusInListEvent({
    required this.orderId,
    required this.status,
  });

  @override
  List<Object> get props => [orderId, status];
}

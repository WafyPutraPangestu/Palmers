import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrdersEvent extends OrderEvent {
  final bool refresh;

  const LoadOrdersEvent({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class LoadMoreOrdersEvent extends OrderEvent {}

class RefreshOrdersEvent extends OrderEvent {
  const RefreshOrdersEvent();

  @override
  List<Object?> get props => [];
}

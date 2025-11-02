import 'package:equatable/equatable.dart';

abstract class CartSummaryEvent extends Equatable {
  const CartSummaryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCartSummaryEvent extends CartSummaryEvent {
  final bool refresh;

  const LoadCartSummaryEvent({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class RefreshCartSummaryEvent extends CartSummaryEvent {
  const RefreshCartSummaryEvent();
}

import 'package:equatable/equatable.dart';
import 'package:palmers/features/cart/domain/entities/cart_entity.dart';

abstract class CartSummaryState extends Equatable {
  const CartSummaryState();

  @override
  List<Object?> get props => [];
}

class CartSummaryInitialState extends CartSummaryState {}

class CartSummaryLoadingState extends CartSummaryState {}

class CartSummaryLoadedState extends CartSummaryState {
  final CartSummaryEntity summary;

  const CartSummaryLoadedState({required this.summary});

  @override
  List<Object?> get props => [summary];
}

class CartSummaryErrorState extends CartSummaryState {
  final String message;
  final CartSummaryEntity? existingSummary;

  const CartSummaryErrorState(this.message, {this.existingSummary});

  @override
  List<Object?> get props => [message, existingSummary];
}

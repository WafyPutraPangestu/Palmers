import 'package:equatable/equatable.dart';

abstract class CartItemsEvent extends Equatable {
  const CartItemsEvent();

  @override
  List<Object?> get props => [];
}

class LoadCartItemsEvent extends CartItemsEvent {
  final bool refresh;
  final int perPage;

  const LoadCartItemsEvent({this.refresh = false, this.perPage = 15});

  @override
  List<Object?> get props => [refresh, perPage];
}

class LoadMoreCartItemsEvent extends CartItemsEvent {
  const LoadMoreCartItemsEvent();
}

class AddToCartEvent extends CartItemsEvent {
  final int productId;
  final int quantity;

  const AddToCartEvent({required this.productId, this.quantity = 1});

  @override
  List<Object?> get props => [productId, quantity];
}

class UpdateCartItemEvent extends CartItemsEvent {
  final int productId;
  final int quantity;

  const UpdateCartItemEvent({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}

class RemoveFromCartEvent extends CartItemsEvent {
  final int productId;

  const RemoveFromCartEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class ClearCartEvent extends CartItemsEvent {
  const ClearCartEvent();
}

class RefreshCartItemsEvent extends CartItemsEvent {
  const RefreshCartItemsEvent();
}

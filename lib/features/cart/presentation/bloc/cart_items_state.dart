import 'package:equatable/equatable.dart';
import 'package:palmers/features/cart/domain/entities/cart_entity.dart';

abstract class CartItemsState extends Equatable {
  const CartItemsState();

  @override
  List<Object?> get props => [];
}

class CartItemsInitialState extends CartItemsState {}

class CartItemsLoadingState extends CartItemsState {}

class CartItemsLoadedState extends CartItemsState {
  final List<CartItemEntity> items;
  final bool hasMore;
  final int? nextCursor;
  final bool isLoadingMore;

  const CartItemsLoadedState({
    required this.items,
    this.hasMore = false,
    this.nextCursor,
    this.isLoadingMore = false,
  });

  CartItemsLoadedState copyWith({
    List<CartItemEntity>? items,
    bool? hasMore,
    int? nextCursor,
    bool? isLoadingMore,
  }) {
    return CartItemsLoadedState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [items, hasMore, nextCursor, isLoadingMore];
}

class CartItemsErrorState extends CartItemsState {
  final String message;
  final List<CartItemEntity>? existingItems;

  const CartItemsErrorState(this.message, {this.existingItems});

  @override
  List<Object?> get props => [message, existingItems];
}

class CartItemsOperationErrorState extends CartItemsState {
  final String message;

  const CartItemsOperationErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class CartItemsOperationSuccessState extends CartItemsState {
  final String message;

  const CartItemsOperationSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

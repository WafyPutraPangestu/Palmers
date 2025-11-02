import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/cart/domain/entities/cart_entity.dart';
import 'package:palmers/features/cart/domain/usecases/add_to_cart_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/clear_cart_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/get_cart_items_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/remove_from_cart_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/update_cart_item_use_case.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_event.dart';
import '../../../../../core/usecase/usecase.dart';
import 'cart_items_event.dart';
import 'cart_items_state.dart';

class CartItemsBloc extends Bloc<CartItemsEvent, CartItemsState> {
  final GetCartItemsUseCase getCartItemsUseCase;
  final AddToCartUseCase addToCartUseCase;
  final UpdateCartItemUseCase updateCartItemUseCase;
  final RemoveFromCartUseCase removeFromCartUseCase;
  final ClearCartUseCase clearCartUseCase;
  final CartSummaryBloc cartSummaryBloc;
  Timer? _refreshTimer;
  bool _isRefreshing = false;

  CartItemsBloc({
    required this.getCartItemsUseCase,
    required this.addToCartUseCase,
    required this.updateCartItemUseCase,
    required this.removeFromCartUseCase,
    required this.clearCartUseCase,
    required this.cartSummaryBloc,
  }) : super(CartItemsInitialState()) {
    on<LoadCartItemsEvent>(_onLoadCartItems);
    on<LoadMoreCartItemsEvent>(_onLoadMoreCartItems);
    on<AddToCartEvent>(_onAddToCart);
    on<UpdateCartItemEvent>(_onUpdateCartItem);
    on<RemoveFromCartEvent>(_onRemoveFromCart);
    on<ClearCartEvent>(_onClearCart);
    // on<RefreshCartItemsEvent>(_onRefreshCartItems);
    on<RefreshCartItemsEvent>(_onRefreshCartItemsDebounced);
  }
  Future<void> _onLoadCartItems(
    LoadCartItemsEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    if (event.refresh || state is CartItemsInitialState) {
      emit(CartItemsLoadingState());
    }

    final result = await getCartItemsUseCase(
      GetCartItemsParams(
        cursor: event.refresh
            ? null
            : (state is CartItemsLoadedState
                  ? (state as CartItemsLoadedState).nextCursor
                  : null),
        perPage: event.perPage,
      ),
    );

    if (!emit.isDone) {
      result.fold(
        (failure) {
          final existingData = state is CartItemsLoadedState
              ? state as CartItemsLoadedState
              : null;
          emit(
            CartItemsErrorState(
              failure.message,
              existingItems: existingData?.items,
            ),
          );
        },
        (items) {
          final uniqueItems = _removeDuplicateItems(items);

          if (event.refresh ||
              state is CartItemsInitialState ||
              state is CartItemsLoadingState) {
            emit(
              CartItemsLoadedState(
                items: uniqueItems,
                hasMore: uniqueItems.length >= event.perPage,
                nextCursor: uniqueItems.isNotEmpty ? uniqueItems.last.id : null,
                isLoadingMore: false,
              ),
            );
          } else if (state is CartItemsLoadedState) {
            final currentState = state as CartItemsLoadedState;

            final mergedItems = [...currentState.items, ...uniqueItems];
            final finalItems = _removeDuplicateItems(mergedItems);

            emit(
              currentState.copyWith(
                items: finalItems,
                hasMore: uniqueItems.length >= event.perPage,
                nextCursor: uniqueItems.isNotEmpty ? uniqueItems.last.id : null,
                isLoadingMore: false,
              ),
            );
          }
        },
      );
    }
  }

  Future<void> _onLoadMoreCartItems(
    LoadMoreCartItemsEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    if (state is CartItemsLoadedState) {
      final currentState = state as CartItemsLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      if (!emit.isDone) {
        emit(currentState.copyWith(isLoadingMore: true));
      }

      final result = await getCartItemsUseCase(
        GetCartItemsParams(cursor: currentState.nextCursor),
      );

      if (!emit.isDone) {
        result.fold(
          (failure) {
            emit(
              CartItemsErrorState(
                failure.message,
                existingItems: currentState.items,
              ),
            );
          },
          (items) {
            final updatedItems = [...currentState.items, ...items];
            emit(
              currentState.copyWith(
                items: updatedItems,
                hasMore: items.length >= 15,
                nextCursor: items.isNotEmpty ? items.last.id : null,
                isLoadingMore: false,
              ),
            );
          },
        );
      }
    }
  }

  Future<void> _onAddToCart(
    AddToCartEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    final result = await addToCartUseCase(
      AddToCartParams(productId: event.productId, quantity: event.quantity),
    );

    if (!emit.isDone) {
      result.fold(
        (failure) {
          emit(CartItemsOperationErrorState(failure.message));
        },
        (cartItem) {
          emit(
            CartItemsOperationSuccessState('Berhasil menambahkan ke keranjang'),
          );

          add(RefreshCartItemsEvent());
          cartSummaryBloc.add(const RefreshCartSummaryEvent());
        },
      );
    }
  }

  Future<void> _onUpdateCartItem(
    UpdateCartItemEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    final result = await updateCartItemUseCase(
      UpdateCartItemParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );

    if (!emit.isDone) {
      result.fold(
        (failure) {
          emit(CartItemsOperationErrorState(failure.message));

          if (state is CartItemsLoadedState) {
            emit(state as CartItemsLoadedState);
          }
        },
        (summary) {
          if (state is CartItemsLoadedState) {
            final currentState = state as CartItemsLoadedState;
            final updatedItems = currentState.items.map((item) {
              if (item.product.id == event.productId) {
                return item.copyWith(
                  quantity: event.quantity,
                  totalPrice: item.product.price * event.quantity,
                );
              }
              return item;
            }).toList();

            emit(currentState.copyWith(items: updatedItems));
          }

          cartSummaryBloc.add(const RefreshCartSummaryEvent());
        },
      );
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCartEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    final result = await removeFromCartUseCase(
      RemoveFromCartParams(productId: event.productId),
    );

    if (!emit.isDone) {
      result.fold(
        (failure) {
          emit(CartItemsOperationErrorState(failure.message));

          if (state is CartItemsLoadedState) {
            emit(state as CartItemsLoadedState);
          }
        },
        (summary) {
          if (state is CartItemsLoadedState) {
            final currentState = state as CartItemsLoadedState;

            final updatedItems = currentState.items
                .where((item) => item.product.id != event.productId)
                .toList();

            emit(currentState.copyWith(items: updatedItems));
          }
          cartSummaryBloc.add(const RefreshCartSummaryEvent());
        },
      );
    }
  }

  Future<void> _onClearCart(
    ClearCartEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    final result = await clearCartUseCase(NoParams());

    if (!emit.isDone) {
      result.fold(
        (failure) {
          emit(CartItemsOperationErrorState(failure.message));

          if (state is CartItemsLoadedState) {
            emit(state as CartItemsLoadedState);
          }
        },
        (summary) {
          emit(
            CartItemsLoadedState(
              items: const [],
              hasMore: false,
              isLoadingMore: false,
            ),
          );
          cartSummaryBloc.add(const RefreshCartSummaryEvent());
        },
      );
    }
  }

  Future<void> _onRefreshCartItems(
    RefreshCartItemsEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    add(LoadCartItemsEvent(refresh: true));
  }

  Future<void> _onRefreshCartItemsDebounced(
    RefreshCartItemsEvent event,
    Emitter<CartItemsState> emit,
  ) async {
    _refreshTimer?.cancel();

    _refreshTimer = Timer(const Duration(milliseconds: 500), () {
      if (!_isRefreshing) {
        _isRefreshing = true;
        add(LoadCartItemsEvent(refresh: true));

        Future.delayed(const Duration(milliseconds: 1000), () {
          _isRefreshing = false;
        });
      }
    });
  }

  List<CartItemEntity> _removeDuplicateItems(List<CartItemEntity> items) {
    final seen = <int>{};
    final uniqueItems = <CartItemEntity>[];

    for (final item in items) {
      if (!seen.contains(item.product.id)) {
        seen.add(item.product.id);
        uniqueItems.add(item);
      }
    }

    return uniqueItems;
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}

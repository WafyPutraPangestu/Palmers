import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_products_use_case.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductsUseCase getProductsUseCase;

  ProductBloc({required this.getProductsUseCase})
    : super(ProductInitialState()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadMoreProductsEvent>(_onLoadMoreProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<SearchProductsEvent>(_onSearchProducts);
    on<FilterProductsEvent>(_onFilterProducts);
    on<SortProductsEvent>(_onSortProducts);
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (event.refresh || state is ProductInitialState) {
      emit(const ProductLoadingState(type: ProductStateType.products));
    }

    final result = await getProductsUseCase(
      GetProductsParams(
        cursor: event.refresh
            ? null
            : (state is ProductLoadedState
                  ? (state as ProductLoadedState).nextCursor
                  : null),
        search: event.search,
        categoryId: event.categoryId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        sortBy: event.sortBy,
        isActive: event.isActive,
        inStock: event.inStock,
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is ProductLoadedState
            ? state as ProductLoadedState
            : null;
        emit(
          ProductErrorState(
            failure.message,
            errorType: ProductStateType.products,
            existingProducts: existingData?.products,
          ),
        );
      },
      (products) {
        if (event.refresh || state is ProductInitialState) {
          emit(
            ProductLoadedState(
              products: products,
              hasMore: products.length >= 15,
              nextCursor: products.isNotEmpty ? products.last.id : null,
              currentSearch: event.search,
              currentCategoryId: event.categoryId,
              currentMinPrice: event.minPrice,
              currentMaxPrice: event.maxPrice,
              currentSortBy: event.sortBy,
              currentIsActive: event.isActive,
              currentInStock: event.inStock,
            ),
          );
        } else if (state is ProductLoadedState) {
          final currentState = state as ProductLoadedState;
          final updatedProducts = [...currentState.products, ...products];
          emit(
            currentState.copyWith(
              products: updatedProducts,
              hasMore: products.length >= 15,
              isLoadingMore: false,
              nextCursor: products.isNotEmpty ? products.last.id : null,
            ),
          );
        } else {
          // ADD THIS ELSE BLOCK - This was missing!
          emit(
            ProductLoadedState(
              products: products,
              hasMore: products.length >= 15,
              nextCursor: products.isNotEmpty ? products.last.id : null,
              currentSearch: event.search,
              currentCategoryId: event.categoryId,
              currentMinPrice: event.minPrice,
              currentMaxPrice: event.maxPrice,
              currentSortBy: event.sortBy,
              currentIsActive: event.isActive,
              currentInStock: event.inStock,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreProducts(
    LoadMoreProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (state is ProductLoadedState) {
      final currentState = state as ProductLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getProductsUseCase(
        GetProductsParams(
          cursor: currentState.nextCursor,
          search: currentState.currentSearch,
          categoryId: currentState.currentCategoryId,
          minPrice: currentState.currentMinPrice,
          maxPrice: currentState.currentMaxPrice,
          sortBy: currentState.currentSortBy,
          isActive: currentState.currentIsActive,
          inStock: currentState.currentInStock,
        ),
      );

      result.fold(
        (failure) {
          emit(
            ProductErrorState(
              failure.message,
              errorType: ProductStateType.loadMore,
              existingProducts: currentState.products,
            ),
          );
        },
        (products) {
          final updatedProducts = [...currentState.products, ...products];

          emit(
            currentState.copyWith(
              products: updatedProducts,
              hasMore: products.length >= 15,
              isLoadingMore: false,
              nextCursor: products.isNotEmpty ? products.last.id : null,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductInitialState());
    add(LoadProductsEvent(refresh: true));
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    add(LoadProductsEvent(refresh: true, search: event.search));
  }

  Future<void> _onFilterProducts(
    FilterProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    add(
      LoadProductsEvent(
        refresh: true,
        categoryId: event.categoryId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        isActive: event.isActive,
        inStock: event.inStock,
      ),
    );
  }

  Future<void> _onSortProducts(
    SortProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (state is ProductLoadedState) {
      final currentState = state as ProductLoadedState;
      add(
        LoadProductsEvent(
          refresh: true,
          search: currentState.currentSearch,
          categoryId: currentState.currentCategoryId,
          minPrice: currentState.currentMinPrice,
          maxPrice: currentState.currentMaxPrice,
          sortBy: event.sortBy,
          isActive: currentState.currentIsActive,
          inStock: currentState.currentInStock,
        ),
      );
    } else {
      add(LoadProductsEvent(refresh: true, sortBy: event.sortBy));
    }
  }
}

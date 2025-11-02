import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/usecases/product/delete_product_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/get_admin_products_use_case.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'admin_product_event.dart';
import 'admin_product_state.dart';

class AdminProductBloc extends Bloc<AdminProductEvent, AdminProductState> {
  final GetAdminProductsUseCase getAdminProductsUseCase;
  final DeleteProductUseCase deleteProductUseCase;

  AdminProductBloc({
    required this.getAdminProductsUseCase,
    required this.deleteProductUseCase,
  }) : super(AdminProductInitialState()) {
    on<LoadAdminProductsEvent>(_onLoadAdminProducts);
    on<LoadMoreAdminProductsEvent>(_onLoadMoreAdminProducts);
    on<RefreshAdminProductsEvent>(_onRefreshAdminProducts);
    on<DeleteProductEvent>(_onDeleteProduct);
  }

  Future<void> _onLoadAdminProducts(
    LoadAdminProductsEvent event,
    Emitter<AdminProductState> emit,
  ) async {
    if (event.refresh || state is AdminProductInitialState) {
      emit(
        const AdminProductLoadingState(type: AdminProductStateType.products),
      );
    }

    final result = await getAdminProductsUseCase(
      GetAdminProductsParams(
        cursor: event.refresh
            ? null
            : (state is AdminProductLoadedState
                  ? (state as AdminProductLoadedState).nextCursor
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
        final existingData = state is AdminProductLoadedState
            ? state as AdminProductLoadedState
            : null;
        emit(
          AdminProductErrorState(
            failure.message,
            errorType: AdminProductStateType.products,
            existingProducts: existingData?.products,
          ),
        );
      },
      (products) {
        if (event.refresh || state is AdminProductInitialState) {
          emit(
            AdminProductLoadedState(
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
        } else if (state is AdminProductLoadedState) {
          final currentState = state as AdminProductLoadedState;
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
          emit(
            AdminProductLoadedState(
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

  Future<void> _onLoadMoreAdminProducts(
    LoadMoreAdminProductsEvent event,
    Emitter<AdminProductState> emit,
  ) async {
    if (state is AdminProductLoadedState) {
      final currentState = state as AdminProductLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getAdminProductsUseCase(
        GetAdminProductsParams(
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
            AdminProductErrorState(
              failure.message,
              errorType: AdminProductStateType.loadMore,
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

  Future<void> _onRefreshAdminProducts(
    RefreshAdminProductsEvent event,
    Emitter<AdminProductState> emit,
  ) async {
    emit(AdminProductInitialState());
    add(
      LoadAdminProductsEvent(
        refresh: true,
        search: event.search,
        categoryId: event.categoryId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        sortBy: event.sortBy,
        isActive: event.isActive,
        inStock: event.inStock,
      ),
    );
  }

  Future<void> _onDeleteProduct(
    DeleteProductEvent event,
    Emitter<AdminProductState> emit,
  ) async {
    emit(const AdminProductLoadingState(type: AdminProductStateType.delete));

    final result = await deleteProductUseCase(
      DeleteProductParams(id: event.productId),
    );

    result.fold(
      (failure) {
        final existingData = state is AdminProductLoadedState
            ? (state as AdminProductLoadedState).products
            : <ProductEntity>[];
        emit(
          AdminProductErrorState(
            failure.message,
            errorType: AdminProductStateType.delete,
            existingProducts: existingData,
          ),
        );
      },
      (success) {
        emit(
          const AdminProductActionSuccessState(
            message: 'Produk berhasil dihapus',
            actionType: AdminProductActionType.delete,
          ),
        );

        add(const RefreshAdminProductsEvent());
      },
    );
  }
}

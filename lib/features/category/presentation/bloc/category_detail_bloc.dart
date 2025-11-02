import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import '../../domain/usecases/get_category_by_slug_use_case.dart';
import 'category_detail_event.dart';
import 'category_detail_state.dart';

class CategoryDetailBloc
    extends Bloc<CategoryDetailEvent, CategoryDetailState> {
  final GetCategoryBySlugUseCase getCategoryBySlugUseCase;

  CategoryDetailBloc({required this.getCategoryBySlugUseCase})
    : super(CategoryDetailInitialState()) {
    on<LoadCategoryDetailEvent>(_onLoadCategoryDetail);
    on<LoadMoreCategoryProductsEvent>(_onLoadMoreCategoryProducts);
    on<RefreshCategoryDetailEvent>(_onRefreshCategoryDetail);
  }

  Future<void> _onLoadCategoryDetail(
    LoadCategoryDetailEvent event,
    Emitter<CategoryDetailState> emit,
  ) async {
    if (event.refresh || state is! CategoryDetailLoadedState) {
      emit(CategoryDetailLoadingState(slug: event.slug));
    }

    final result = await getCategoryBySlugUseCase(
      GetCategoryBySlugParams(slug: event.slug),
    );

    result.fold((failure) => emit(CategoryDetailErrorState(failure.message)), (
      categoryDetail,
    ) {
      final hasMoreProducts = categoryDetail.pagination?.hasNextPage ?? false;
      emit(
        CategoryDetailLoadedState(
          categoryDetail: categoryDetail,
          hasMoreProducts: hasMoreProducts,
        ),
      );
    });
  }

  Future<void> _onLoadMoreCategoryProducts(
    LoadMoreCategoryProductsEvent event,
    Emitter<CategoryDetailState> emit,
  ) async {
    if (state is CategoryDetailLoadedState) {
      final currentState = state as CategoryDetailLoadedState;
      if (!currentState.hasMoreProducts || currentState.isLoadingMoreProducts) {
        return;
      }

      emit(currentState.copyWith(isLoadingMoreProducts: true));

      final nextCursor = currentState.categoryDetail.pagination?.nextCursor;
      final result = await getCategoryBySlugUseCase(
        GetCategoryBySlugParams(slug: event.slug, cursor: nextCursor),
      );

      result.fold(
        (failure) => emit(CategoryDetailErrorState(failure.message)),
        (newCategoryDetail) {
          // Gabungkan products dengan tipe yang benar
          final updatedProducts = <ProductEntity>[
            ...currentState.categoryDetail.products,
            ...newCategoryDetail.products,
          ];

          final updatedCategoryDetail = CategoryDetailEntity(
            id: currentState.categoryDetail.id,
            name: currentState.categoryDetail.name,
            slug: currentState.categoryDetail.slug,
            imageUrl: currentState.categoryDetail.imageUrl,
            productsCount: currentState.categoryDetail.productsCount,
            createdAt: currentState.categoryDetail.createdAt,
            updatedAt: currentState.categoryDetail.updatedAt,
            products: updatedProducts,
            pagination: newCategoryDetail.pagination,
          );

          emit(
            currentState.copyWith(
              categoryDetail: updatedCategoryDetail,
              hasMoreProducts:
                  newCategoryDetail.pagination?.hasNextPage ?? false,
              isLoadingMoreProducts: false,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshCategoryDetail(
    RefreshCategoryDetailEvent event,
    Emitter<CategoryDetailState> emit,
  ) async {
    add(LoadCategoryDetailEvent(slug: event.slug, refresh: true));
  }
}

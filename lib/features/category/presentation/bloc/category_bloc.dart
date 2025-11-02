import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/usecases/category/delete_category_use_case.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';
import '../../domain/usecases/get_categories_use_case.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetCategoriesUseCase getCategoriesUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;

  CategoryBloc({
    required this.getCategoriesUseCase,
    required this.deleteCategoryUseCase,
  }) : super(CategoryInitialState()) {
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<LoadMoreCategoriesEvent>(_onLoadMoreCategories);
    on<RefreshCategoriesEvent>(_onRefreshCategories);
    on<DeleteCategoryEvent>(_onDeleteCategory);
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    if (event.refresh || state is CategoryInitialState) {
      emit(const CategoryLoadingState(type: CategoryStateType.categories));
    }

    final result = await getCategoriesUseCase(
      GetCategoriesParams(
        cursor: event.refresh
            ? null
            : (state is CategoryLoadedState
                  ? (state as CategoryLoadedState).nextCursor
                  : null),
        perPage: event.perPage ?? 15, // Pass perPage dari event
        search: event.search,
        hasProducts: event.hasProducts,
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is CategoryLoadedState
            ? state as CategoryLoadedState
            : null;
        emit(
          CategoryErrorState(
            failure.message,
            errorType: CategoryStateType.categories,
            existingCategories: existingData?.categories,
          ),
        );
      },
      (categories) {
        // Tentukan perPage untuk check hasMore
        final effectivePerPage = event.perPage ?? 15;

        if (event.refresh || state is CategoryInitialState) {
          emit(
            CategoryLoadedState(
              categories: categories,
              hasMore: categories.length >= effectivePerPage,
              nextCursor: categories.isNotEmpty ? categories.last.id : null,
              currentSearch: event.search,
              currentHasProducts: event.hasProducts,
              currentPerPage: event.perPage, // Simpan perPage saat ini
            ),
          );
        } else if (state is CategoryLoadedState) {
          final currentState = state as CategoryLoadedState;
          final updatedCategories = [...currentState.categories, ...categories];
          emit(
            currentState.copyWith(
              categories: updatedCategories,
              hasMore: categories.length >= effectivePerPage,
              isLoadingMore: false,
              nextCursor: categories.isNotEmpty ? categories.last.id : null,
            ),
          );
        } else {
          emit(
            CategoryLoadedState(
              categories: categories,
              hasMore: categories.length >= effectivePerPage,
              nextCursor: categories.isNotEmpty ? categories.last.id : null,
              currentSearch: event.search,
              currentHasProducts: event.hasProducts,
              currentPerPage: event.perPage,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreCategories(
    LoadMoreCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    if (state is CategoryLoadedState) {
      final currentState = state as CategoryLoadedState;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getCategoriesUseCase(
        GetCategoriesParams(
          cursor: currentState.nextCursor,
          perPage: currentState.currentPerPage ?? 15,
          search: currentState.currentSearch,
          hasProducts: currentState.currentHasProducts,
        ),
      );

      result.fold(
        (failure) {
          emit(
            CategoryErrorState(
              failure.message,
              errorType: CategoryStateType.loadMore,
              existingCategories: currentState.categories,
            ),
          );
        },
        (categories) {
          final effectivePerPage = currentState.currentPerPage ?? 15;
          final updatedCategories = [...currentState.categories, ...categories];
          emit(
            currentState.copyWith(
              categories: updatedCategories,
              hasMore: categories.length >= effectivePerPage,
              isLoadingMore: false,
              nextCursor: categories.isNotEmpty ? categories.last.id : null,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshCategories(
    RefreshCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(CategoryInitialState());
    add(
      LoadCategoriesEvent(
        refresh: true,
        perPage: event.perPage, // Pass perPage
        search: event.search,
        hasProducts: event.hasProducts,
      ),
    );
  }

  Future<void> _onDeleteCategory(
    DeleteCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoadingState(type: CategoryStateType.delete));

    final result = await deleteCategoryUseCase(
      DeleteCategoryParams(id: event.categoryId),
    );

    result.fold(
      (failure) {
        final existingData = state is CategoryLoadedState
            ? (state as CategoryLoadedState).categories
            : <CategoryEntity>[];
        emit(
          CategoryErrorState(
            failure.message,
            errorType: CategoryStateType.delete,
            existingCategories: existingData,
          ),
        );
      },
      (success) {
        emit(
          CategoryActionSuccessState(
            message: 'Kategori berhasil dihapus',
            actionType: CategoryActionType.delete,
          ),
        );

        add(const RefreshCategoriesEvent());
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import 'package:palmers/features/rating/domain/usecases/get_product_ratings_use_case.dart';
import 'product_ratings_event.dart';
import 'product_ratings_state.dart';

class ProductRatingsBloc
    extends Bloc<ProductRatingsEvent, ProductRatingsState> {
  final GetProductRatingsUseCase getProductRatingsUseCase;

  ProductRatingsBloc({required this.getProductRatingsUseCase})
    : super(ProductRatingsInitialState()) {
    on<LoadProductRatingsEvent>(_onLoadProductRatings);
    on<LoadMoreProductRatingsEvent>(_onLoadMoreProductRatings);
    on<RefreshProductRatingsEvent>(_onRefreshProductRatings);
  }

  Future<void> _onLoadProductRatings(
    LoadProductRatingsEvent event,
    Emitter<ProductRatingsState> emit,
  ) async {
    if (event.refresh || state is ProductRatingsInitialState) {
      emit(const ProductRatingsLoadingState());
    }

    final result = await getProductRatingsUseCase(
      GetProductRatingsParams(
        productId: event.productId,
        cursor: event.refresh
            ? null
            : (state is ProductRatingsLoadedState
                  ? (state as ProductRatingsLoadedState).nextCursor
                  : null),
        perPage: event.perPage,
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is ProductRatingsLoadedState
            ? (state as ProductRatingsLoadedState).ratings
            : null;
        emit(
          ProductRatingsErrorState(
            failure.message,
            existingRatings: existingData,
            productId: event.productId,
          ),
        );
      },
      (paginatedResponse) {
        final ratings = paginatedResponse.data;
        final pagination = paginatedResponse.pagination;

        if (event.refresh || state is ProductRatingsInitialState) {
          emit(
            ProductRatingsLoadedState(
              ratings: ratings,
              hasMore: pagination.hasNextPage,
              nextCursor: pagination.nextCursor,
              currentPerPage: event.perPage,
              productId: event.productId,
            ),
          );
        } else if (state is ProductRatingsLoadedState) {
          final currentState = state as ProductRatingsLoadedState;
          final updatedRatings = [...currentState.ratings, ...ratings];
          emit(
            currentState.copyWith(
              ratings: updatedRatings,
              hasMore: pagination.hasNextPage,
              isLoadingMore: false,
              nextCursor: pagination.nextCursor,
            ),
          );
        } else {
          emit(
            ProductRatingsLoadedState(
              ratings: ratings,
              hasMore: pagination.hasNextPage,
              nextCursor: pagination.nextCursor,
              currentPerPage: event.perPage,
              productId: event.productId,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreProductRatings(
    LoadMoreProductRatingsEvent event,
    Emitter<ProductRatingsState> emit,
  ) async {
    if (state is ProductRatingsLoadedState) {
      final currentState = state as ProductRatingsLoadedState;

      if (!currentState.hasMore ||
          currentState.isLoadingMore ||
          currentState.productId != event.productId)
        return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getProductRatingsUseCase(
        GetProductRatingsParams(
          productId: event.productId,
          cursor: currentState.nextCursor,
          perPage: currentState.currentPerPage,
        ),
      );

      result.fold(
        (failure) {
          emit(
            ProductRatingsErrorState(
              failure.message,
              existingRatings: currentState.ratings,
              productId: event.productId,
            ),
          );
        },
        (paginatedResponse) {
          final ratings = paginatedResponse.data;
          final pagination = paginatedResponse.pagination;
          final updatedRatings = [...currentState.ratings, ...ratings];

          emit(
            currentState.copyWith(
              ratings: updatedRatings,
              hasMore: pagination.hasNextPage,
              isLoadingMore: false,
              nextCursor: pagination.nextCursor,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshProductRatings(
    RefreshProductRatingsEvent event,
    Emitter<ProductRatingsState> emit,
  ) async {
    emit(ProductRatingsInitialState());

    add(
      LoadProductRatingsEvent(
        productId: event.productId,
        refresh: true,
        perPage: event.perPage,
      ),
    );
  }
}

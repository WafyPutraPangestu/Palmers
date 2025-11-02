import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/rating/domain/usecases/get_user_ratings_use_case.dart';
import 'user_ratings_event.dart';
import 'user_ratings_state.dart';

class UserRatingsBloc extends Bloc<UserRatingsEvent, UserRatingsState> {
  final GetUserRatingsUseCase getUserRatingsUseCase;

  UserRatingsBloc({required this.getUserRatingsUseCase})
    : super(UserRatingsInitialState()) {
    on<LoadUserRatingsEvent>(_onLoadUserRatings);
    on<LoadMoreUserRatingsEvent>(_onLoadMoreUserRatings);
    on<RefreshUserRatingsEvent>(_onRefreshUserRatings);
  }

  Future<void> _onLoadUserRatings(
    LoadUserRatingsEvent event,
    Emitter<UserRatingsState> emit,
  ) async {
    if (event.refresh || state is UserRatingsInitialState) {
      emit(const UserRatingsLoadingState());
    }

    final result = await getUserRatingsUseCase(
      GetUserRatingsParams(
        cursor: event.refresh
            ? null
            : (state is UserRatingsLoadedState
                  ? (state as UserRatingsLoadedState).nextCursor
                  : null),
        perPage: event.perPage,
      ),
    );

    result.fold(
      (failure) {
        final existingData = state is UserRatingsLoadedState
            ? (state as UserRatingsLoadedState).ratings
            : null;
        emit(
          UserRatingsErrorState(failure.message, existingRatings: existingData),
        );
      },
      (paginatedResponse) {
        final ratings = paginatedResponse.data;
        final pagination = paginatedResponse.pagination;

        if (event.refresh || state is UserRatingsInitialState) {
          emit(
            UserRatingsLoadedState(
              ratings: ratings,
              hasMore: pagination.hasNextPage,
              nextCursor: pagination.nextCursor,
              currentPerPage: event.perPage,
            ),
          );
        } else if (state is UserRatingsLoadedState) {
          final currentState = state as UserRatingsLoadedState;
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
            UserRatingsLoadedState(
              ratings: ratings,
              hasMore: pagination.hasNextPage,
              nextCursor: pagination.nextCursor,
              currentPerPage: event.perPage,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadMoreUserRatings(
    LoadMoreUserRatingsEvent event,
    Emitter<UserRatingsState> emit,
  ) async {
    if (state is UserRatingsLoadedState) {
      final currentState = state as UserRatingsLoadedState;

      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      final result = await getUserRatingsUseCase(
        GetUserRatingsParams(
          cursor: currentState.nextCursor,
          perPage: currentState.currentPerPage,
        ),
      );

      result.fold(
        (failure) {
          emit(
            UserRatingsErrorState(
              failure.message,
              existingRatings: currentState.ratings,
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

  Future<void> _onRefreshUserRatings(
    RefreshUserRatingsEvent event,
    Emitter<UserRatingsState> emit,
  ) async {
    emit(UserRatingsInitialState());

    add(LoadUserRatingsEvent(refresh: true, perPage: event.perPage));
  }
}

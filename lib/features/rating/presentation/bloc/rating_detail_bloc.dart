import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/rating/domain/usecases/get_rating_by_id_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/get_user_rating_for_product_use_case.dart';
import 'rating_detail_event.dart';
import 'rating_detail_state.dart';

class RatingDetailBloc extends Bloc<RatingDetailEvent, RatingDetailState> {
  final GetRatingByIdUseCase getRatingByIdUseCase;
  final GetUserRatingForProductUseCase getUserRatingForProductUseCase;

  RatingDetailBloc({
    required this.getRatingByIdUseCase,
    required this.getUserRatingForProductUseCase,
  }) : super(RatingDetailInitialState()) {
    on<LoadRatingDetailEvent>(_onLoadRatingDetail);
    on<LoadUserRatingForProductEvent>(_onLoadUserRatingForProduct);
  }

  Future<void> _onLoadRatingDetail(
    LoadRatingDetailEvent event,
    Emitter<RatingDetailState> emit,
  ) async {
    emit(const RatingDetailLoadingState());

    final result = await getRatingByIdUseCase(
      GetRatingByIdParams(id: event.ratingId),
    );

    result.fold(
      (failure) {
        emit(RatingDetailErrorState(failure.message));
      },
      (rating) {
        emit(RatingDetailLoadedState(rating: rating));
      },
    );
  }

  Future<void> _onLoadUserRatingForProduct(
    LoadUserRatingForProductEvent event,
    Emitter<RatingDetailState> emit,
  ) async {
    emit(const RatingDetailLoadingState());

    final result = await getUserRatingForProductUseCase(
      GetUserRatingForProductParams(productId: event.productId),
    );

    result.fold(
      (failure) {
        emit(RatingDetailErrorState(failure.message));
      },
      (rating) {
        emit(
          UserRatingForProductLoadedState(
            productId: event.productId,
            rating: rating,
          ),
        );
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/rating/domain/usecases/create_rating_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/update_rating_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/delete_rating_use_case.dart';
import 'rating_actions_event.dart';
import 'rating_actions_state.dart';

class RatingActionsBloc extends Bloc<RatingActionsEvent, RatingActionsState> {
  final CreateRatingUseCase createRatingUseCase;
  final UpdateRatingUseCase updateRatingUseCase;
  final DeleteRatingUseCase deleteRatingUseCase;

  RatingActionsBloc({
    required this.createRatingUseCase,
    required this.updateRatingUseCase,
    required this.deleteRatingUseCase,
  }) : super(RatingActionsInitialState()) {
    on<CreateRatingEvent>(_onCreateRating);
    on<UpdateRatingEvent>(_onUpdateRating);
    on<DeleteRatingEvent>(_onDeleteRating);
  }

  Future<void> _onCreateRating(
    CreateRatingEvent event,
    Emitter<RatingActionsState> emit,
  ) async {
    emit(const RatingActionsLoadingState(type: RatingActionType.create));

    final result = await createRatingUseCase(
      CreateRatingParams(
        ratingData: {
          'product_id': event.productId,
          'rating': event.rating,
          'review': event.review,
        },
        imagePaths: event.imagePaths,
      ),
    );

    result.fold(
      (failure) {
        emit(
          RatingActionsErrorState(
            failure.message,
            actionType: RatingActionType.create,
          ),
        );
      },
      (rating) {
        emit(
          RatingActionsSuccessState(
            message: 'Rating berhasil ditambahkan',
            actionType: RatingActionType.create,
            rating: rating,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateRating(
    UpdateRatingEvent event,
    Emitter<RatingActionsState> emit,
  ) async {
    emit(const RatingActionsLoadingState(type: RatingActionType.update));

    final result = await updateRatingUseCase(
      UpdateRatingParams(
        id: event.ratingId,
        ratingData: {'rating': event.rating, 'review': event.review},
        imagePaths: event.imagePaths,
      ),
    );

    result.fold(
      (failure) {
        emit(
          RatingActionsErrorState(
            failure.message,
            actionType: RatingActionType.update,
          ),
        );
      },
      (rating) {
        emit(
          RatingActionsSuccessState(
            message: 'Rating berhasil diperbarui',
            actionType: RatingActionType.update,
            rating: rating,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteRating(
    DeleteRatingEvent event,
    Emitter<RatingActionsState> emit,
  ) async {
    emit(const RatingActionsLoadingState(type: RatingActionType.delete));

    final result = await deleteRatingUseCase(
      DeleteRatingParams(id: event.ratingId),
    );

    result.fold(
      (failure) {
        emit(
          RatingActionsErrorState(
            failure.message,
            actionType: RatingActionType.delete,
          ),
        );
      },
      (success) {
        emit(
          const RatingActionsSuccessState(
            message: 'Rating berhasil dihapus',
            actionType: RatingActionType.delete,
          ),
        );
      },
    );
  }
}

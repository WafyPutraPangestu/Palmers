import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/rating/domain/usecases/check_rating_eligibility_use_case.dart';
import 'rating_eligibility_event.dart';
import 'rating_eligibility_state.dart';

class RatingEligibilityBloc
    extends Bloc<RatingEligibilityEvent, RatingEligibilityState> {
  final CheckRatingEligibilityUseCase checkRatingEligibilityUseCase;

  RatingEligibilityBloc({required this.checkRatingEligibilityUseCase})
    : super(RatingEligibilityInitialState()) {
    on<CheckRatingEligibilityEvent>(_onCheckRatingEligibility);
  }

  Future<void> _onCheckRatingEligibility(
    CheckRatingEligibilityEvent event,
    Emitter<RatingEligibilityState> emit,
  ) async {
    emit(const RatingEligibilityLoadingState());

    final result = await checkRatingEligibilityUseCase(
      CheckRatingEligibilityParams(productId: event.productId),
    );

    result.fold(
      (failure) {
        emit(RatingEligibilityErrorState(failure.message));
      },
      (eligibility) {
        emit(
          RatingEligibilityLoadedState(
            productId: event.productId,
            eligibility: eligibility,
          ),
        );
      },
    );
  }
}

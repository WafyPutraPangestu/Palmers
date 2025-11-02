import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_eligibility_entity.dart';

abstract class RatingEligibilityState extends Equatable {
  const RatingEligibilityState();

  @override
  List<Object?> get props => [];
}

class RatingEligibilityInitialState extends RatingEligibilityState {}

class RatingEligibilityLoadingState extends RatingEligibilityState {
  const RatingEligibilityLoadingState();
}

class RatingEligibilityLoadedState extends RatingEligibilityState {
  final int productId;
  final RatingEligibilityEntity eligibility;

  const RatingEligibilityLoadedState({
    required this.productId,
    required this.eligibility,
  });

  @override
  List<Object?> get props => [productId, eligibility];
}

class RatingEligibilityErrorState extends RatingEligibilityState {
  final String message;

  const RatingEligibilityErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

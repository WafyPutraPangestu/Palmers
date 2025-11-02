import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';

abstract class RatingDetailState extends Equatable {
  const RatingDetailState();

  @override
  List<Object?> get props => [];
}

class RatingDetailInitialState extends RatingDetailState {}

class RatingDetailLoadingState extends RatingDetailState {
  const RatingDetailLoadingState();
}

class RatingDetailLoadedState extends RatingDetailState {
  final RatingDetailEntity rating;

  const RatingDetailLoadedState({required this.rating});

  @override
  List<Object?> get props => [rating];
}

class UserRatingForProductLoadedState extends RatingDetailState {
  final int productId;
  final RatingDetailEntity rating;

  const UserRatingForProductLoadedState({
    required this.productId,
    required this.rating,
  });

  @override
  List<Object?> get props => [productId, rating];
}

class RatingDetailErrorState extends RatingDetailState {
  final String message;

  const RatingDetailErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

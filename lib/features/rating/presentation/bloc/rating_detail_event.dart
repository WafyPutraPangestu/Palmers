import 'package:equatable/equatable.dart';

abstract class RatingDetailEvent extends Equatable {
  const RatingDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadRatingDetailEvent extends RatingDetailEvent {
  final int ratingId;

  const LoadRatingDetailEvent({required this.ratingId});

  @override
  List<Object?> get props => [ratingId];
}

class LoadUserRatingForProductEvent extends RatingDetailEvent {
  final int productId;

  const LoadUserRatingForProductEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

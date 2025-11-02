import 'package:equatable/equatable.dart';

abstract class RatingActionsEvent extends Equatable {
  const RatingActionsEvent();

  @override
  List<Object?> get props => [];
}

class CreateRatingEvent extends RatingActionsEvent {
  final int productId;
  final int rating;
  final String? review;
  final List<String> imagePaths;

  const CreateRatingEvent({
    required this.productId,
    required this.rating,
    this.review,
    this.imagePaths = const [],
  });

  @override
  List<Object?> get props => [productId, rating, review, imagePaths];
}

class UpdateRatingEvent extends RatingActionsEvent {
  final int ratingId;
  final int rating;
  final String? review;
  final List<String> imagePaths;

  const UpdateRatingEvent({
    required this.ratingId,
    required this.rating,
    this.review,
    this.imagePaths = const [],
  });

  @override
  List<Object?> get props => [ratingId, rating, review, imagePaths];
}

class DeleteRatingEvent extends RatingActionsEvent {
  final int ratingId;

  const DeleteRatingEvent({required this.ratingId});

  @override
  List<Object?> get props => [ratingId];
}

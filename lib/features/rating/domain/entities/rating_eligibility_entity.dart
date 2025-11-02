import 'package:equatable/equatable.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

class RatingEligibilityEntity extends Equatable {
  final bool canRate;
  final bool hasRated;
  final RatingEntity? existingRating;

  const RatingEligibilityEntity({
    required this.canRate,
    required this.hasRated,
    this.existingRating,
  });

  @override
  List<Object?> get props => [canRate, hasRated, existingRating];
}

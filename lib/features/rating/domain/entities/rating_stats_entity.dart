import 'package:equatable/equatable.dart';

class RatingStatsEntity extends Equatable {
  final double averageRating;
  final int totalRatings;
  final Map<int, RatingDistributionEntity> ratingDistribution;

  const RatingStatsEntity({
    required this.averageRating,
    required this.totalRatings,
    required this.ratingDistribution,
  });

  @override
  List<Object?> get props => [averageRating, totalRatings, ratingDistribution];
}

class RatingDistributionEntity extends Equatable {
  final int count;
  final double percentage;

  const RatingDistributionEntity({
    required this.count,
    required this.percentage,
  });

  @override
  List<Object?> get props => [count, percentage];
}

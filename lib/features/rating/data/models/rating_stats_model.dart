import 'package:palmers/features/products/data/models/product_detail_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_stats_entity.dart';

class RatingStatsModel extends RatingStatsEntity {
  const RatingStatsModel({
    required super.averageRating,
    required super.totalRatings,
    required super.ratingDistribution,
  });

  factory RatingStatsModel.fromJson(Map<String, dynamic> json) {
    final distributionData =
        json['rating_distribution'] as Map<String, dynamic>? ?? {};
    final ratingDistribution = <int, RatingDistributionEntity>{};

    for (int i = 1; i <= 5; i++) {
      final data =
          distributionData[i.toString()] as Map<String, dynamic>? ?? {};
      ratingDistribution[i] = RatingDistributionModel.fromJson(data);
    }

    return RatingStatsModel(
      averageRating:
          ProductDetailModel.parseDoubleSafely(json['average_rating']) ?? 0.0,
      totalRatings:
          ProductDetailModel.parseIntSafely(json['total_ratings']) ?? 0,
      ratingDistribution: ratingDistribution,
    );
  }

  RatingStatsEntity toEntity() => RatingStatsEntity(
    averageRating: averageRating,
    totalRatings: totalRatings,
    ratingDistribution: ratingDistribution,
  );
}

class RatingDistributionModel extends RatingDistributionEntity {
  const RatingDistributionModel({
    required super.count,
    required super.percentage,
  });

  factory RatingDistributionModel.fromJson(Map<String, dynamic> json) {
    return RatingDistributionModel(
      count: ProductDetailModel.parseIntSafely(json['count']) ?? 0,
      percentage:
          ProductDetailModel.parseDoubleSafely(json['percentage']) ?? 0.0,
    );
  }

  RatingDistributionEntity toEntity() =>
      RatingDistributionEntity(count: count, percentage: percentage);
}

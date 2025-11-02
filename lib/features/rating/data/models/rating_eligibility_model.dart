import 'package:palmers/features/rating/data/models/rating_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_eligibility_entity.dart';

class RatingEligibilityModel extends RatingEligibilityEntity {
  const RatingEligibilityModel({
    required super.canRate,
    required super.hasRated,
    super.existingRating,
  });

  factory RatingEligibilityModel.fromJson(Map<String, dynamic> json) {
    RatingModel? existingRating;
    if (json['existing_rating'] != null) {
      existingRating = RatingModel.fromJson(json['existing_rating']);
    }

    return RatingEligibilityModel(
      canRate: json['can_rate'] == true,
      hasRated: json['has_rated'] == true,
      existingRating: existingRating,
    );
  }

  RatingEligibilityEntity toEntity() => RatingEligibilityEntity(
    canRate: canRate,
    hasRated: hasRated,
    existingRating: (existingRating as RatingModel?)?.toEntity(),
  );
}

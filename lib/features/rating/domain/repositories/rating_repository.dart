import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_eligibility_entity.dart';
import 'package:palmers/core/network/api_response.dart';

abstract class RatingRepository {
  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>> getUserRatings({
    int? cursor,
    int perPage = 15,
  });

  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>>
  getProductRatings({required int productId, int? cursor, int perPage = 15});

  Future<Either<Failure, RatingDetailEntity>> getRatingById(int id);
  Future<Either<Failure, RatingDetailEntity>> getUserRatingForProduct(
    int productId,
  );
  Future<Either<Failure, RatingDetailEntity>> createRating(
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  );
  Future<Either<Failure, RatingDetailEntity>> updateRating(
    int id,
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  );
  Future<Either<Failure, bool>> deleteRating(int id);

  Future<Either<Failure, RatingEligibilityEntity>> checkRatingEligibility(
    int productId,
  );
}

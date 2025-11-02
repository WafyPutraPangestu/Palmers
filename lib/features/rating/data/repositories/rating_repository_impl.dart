import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/app_error.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/rating/data/datasources/rating_remote_data_source.dart';
import 'package:palmers/features/rating/data/models/rating_model.dart';
import 'package:palmers/features/rating/data/models/rating_stats_model.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/entities/rating_eligibility_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class RatingRepositoryImpl implements RatingRepository {
  final RatingRemoteDataSource remoteDataSource;

  const RatingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>> getUserRatings({
    int? cursor,
    int perPage = 15,
  }) async {
    try {
      final result = await remoteDataSource.getUserRatings(
        cursor: cursor,
        perPage: perPage,
      );

      if (result.success) {
        final entities = result.data.map((model) => model.toEntity()).toList();
        final paginatedResponse = PaginatedApiResponse<RatingEntity>(
          success: result.success,
          message: result.message,
          data: entities,
          pagination: result.pagination,
        );
        return Right(paginatedResponse);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching user ratings: $e');
      return Left(ServerFailure('Gagal mengambil rating pengguna'));
    }
  }

  @override
  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>>
  getProductRatings({
    required int productId,
    int? cursor,
    int perPage = 15,
  }) async {
    try {
      final result = await remoteDataSource.getProductRatings(
        productId: productId,
        cursor: cursor,
        perPage: perPage,
      );

      if (result.success) {
        final entities = result.data.map((model) => model.toEntity()).toList();
        final paginatedResponse = PaginatedApiResponse<RatingEntity>(
          success: result.success,
          message: result.message,
          data: entities,
          pagination: result.pagination,
        );
        return Right(paginatedResponse);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching user ratings: $e');
      return Left(ServerFailure('Gagal mengambil rating pengguna'));
    }
  }

  @override
  Future<Either<Failure, RatingDetailEntity>> getRatingById(int id) async {
    try {
      final result = await remoteDataSource.getRatingById(id);

      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching rating detail: $e');
      return Left(ServerFailure('Gagal mengambil detail rating'));
    }
  }

  @override
  Future<Either<Failure, RatingDetailEntity>> getUserRatingForProduct(
    int productId,
  ) async {
    try {
      final result = await remoteDataSource.getUserRatingForProduct(productId);

      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching user rating for product: $e');
      return Left(ServerFailure('Gagal mengambil rating pengguna'));
    }
  }

  @override
  Future<Either<Failure, RatingDetailEntity>> createRating(
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  ) async {
    try {
      final result = await remoteDataSource.createRating(
        ratingData,
        imagePaths,
      );

      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error creating rating: $e');
      return Left(ServerFailure('Gagal menambahkan rating'));
    }
  }

  @override
  Future<Either<Failure, RatingDetailEntity>> updateRating(
    int id,
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  ) async {
    try {
      final result = await remoteDataSource.updateRating(
        id,
        ratingData,
        imagePaths,
      );

      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error updating rating: $e');
      return Left(ServerFailure('Gagal memperbarui rating'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteRating(int id) async {
    try {
      final result = await remoteDataSource.deleteRating(id);

      if (result.success) {
        return const Right(true);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error deleting rating: $e');
      return Left(ServerFailure('Gagal menghapus rating'));
    }
  }

  @override
  Future<Either<Failure, RatingEligibilityEntity>> checkRatingEligibility(
    int productId,
  ) async {
    try {
      final result = await remoteDataSource.checkRatingEligibility(productId);

      if (result.success && result.data != null) {
        return Right(result.data!.toEntity());
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error checking rating eligibility: $e');
      return Left(ServerFailure('Gagal mengecek eligibilitas rating'));
    }
  }
}

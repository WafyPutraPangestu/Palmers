import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class UpdateRatingUseCase
    implements UseCase<RatingDetailEntity, UpdateRatingParams> {
  final RatingRepository repository;

  const UpdateRatingUseCase(this.repository);

  @override
  Future<Either<Failure, RatingDetailEntity>> call(
    UpdateRatingParams params,
  ) async {
    return await repository.updateRating(
      params.id,
      params.ratingData,
      params.imagePaths,
    );
  }
}

class UpdateRatingParams extends Equatable {
  final int id;
  final Map<String, dynamic> ratingData;
  final List<String> imagePaths;

  const UpdateRatingParams({
    required this.id,
    required this.ratingData,
    this.imagePaths = const [],
  });

  @override
  List<Object> get props => [id, ratingData, imagePaths];
}

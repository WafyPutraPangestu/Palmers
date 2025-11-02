import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class CreateRatingUseCase
    implements UseCase<RatingDetailEntity, CreateRatingParams> {
  final RatingRepository repository;

  const CreateRatingUseCase(this.repository);

  @override
  Future<Either<Failure, RatingDetailEntity>> call(
    CreateRatingParams params,
  ) async {
    return await repository.createRating(params.ratingData, params.imagePaths);
  }
}

class CreateRatingParams extends Equatable {
  final Map<String, dynamic> ratingData;
  final List<String> imagePaths;

  const CreateRatingParams({
    required this.ratingData,
    this.imagePaths = const [],
  });

  @override
  List<Object> get props => [ratingData, imagePaths];
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class GetRatingByIdUseCase
    implements UseCase<RatingDetailEntity, GetRatingByIdParams> {
  final RatingRepository repository;

  const GetRatingByIdUseCase(this.repository);

  @override
  Future<Either<Failure, RatingDetailEntity>> call(
    GetRatingByIdParams params,
  ) async {
    return await repository.getRatingById(params.id);
  }
}

class GetRatingByIdParams extends Equatable {
  final int id;

  const GetRatingByIdParams({required this.id});

  @override
  List<Object> get props => [id];
}

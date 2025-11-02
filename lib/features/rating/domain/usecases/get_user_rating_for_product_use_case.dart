import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class GetUserRatingForProductUseCase
    implements UseCase<RatingDetailEntity, GetUserRatingForProductParams> {
  final RatingRepository repository;

  const GetUserRatingForProductUseCase(this.repository);

  @override
  Future<Either<Failure, RatingDetailEntity>> call(
    GetUserRatingForProductParams params,
  ) async {
    return await repository.getUserRatingForProduct(params.productId);
  }
}

class GetUserRatingForProductParams extends Equatable {
  final int productId;

  const GetUserRatingForProductParams({required this.productId});

  @override
  List<Object> get props => [productId];
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_eligibility_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class CheckRatingEligibilityUseCase
    implements UseCase<RatingEligibilityEntity, CheckRatingEligibilityParams> {
  final RatingRepository repository;

  const CheckRatingEligibilityUseCase(this.repository);

  @override
  Future<Either<Failure, RatingEligibilityEntity>> call(
    CheckRatingEligibilityParams params,
  ) async {
    return await repository.checkRatingEligibility(params.productId);
  }
}

class CheckRatingEligibilityParams extends Equatable {
  final int productId;

  const CheckRatingEligibilityParams({required this.productId});

  @override
  List<Object> get props => [productId];
}

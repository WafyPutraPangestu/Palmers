import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class GetProductRatingsUseCase
    implements
        UseCase<PaginatedApiResponse<RatingEntity>, GetProductRatingsParams> {
  final RatingRepository repository;

  const GetProductRatingsUseCase(this.repository);

  @override
  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>> call(
    GetProductRatingsParams params,
  ) async {
    return await repository.getProductRatings(
      productId: params.productId,
      cursor: params.cursor,
      perPage: params.perPage,
    );
  }
}

class GetProductRatingsParams extends Equatable {
  final int productId;
  final int? cursor;
  final int perPage;

  const GetProductRatingsParams({
    required this.productId,
    this.cursor,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [productId, cursor, perPage];
}

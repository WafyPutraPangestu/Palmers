import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class GetUserRatingsUseCase
    implements
        UseCase<PaginatedApiResponse<RatingEntity>, GetUserRatingsParams> {
  final RatingRepository repository;

  const GetUserRatingsUseCase(this.repository);

  @override
  Future<Either<Failure, PaginatedApiResponse<RatingEntity>>> call(
    GetUserRatingsParams params,
  ) async {
    return await repository.getUserRatings(
      cursor: params.cursor,
      perPage: params.perPage,
    );
  }
}

class GetUserRatingsParams extends Equatable {
  final int? cursor;
  final int perPage;

  const GetUserRatingsParams({this.cursor, this.perPage = 15});

  @override
  List<Object?> get props => [cursor, perPage];
}

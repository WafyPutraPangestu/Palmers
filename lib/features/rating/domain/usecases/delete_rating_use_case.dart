import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';

class DeleteRatingUseCase implements UseCase<bool, DeleteRatingParams> {
  final RatingRepository repository;

  const DeleteRatingUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(DeleteRatingParams params) async {
    return await repository.deleteRating(params.id);
  }
}

class DeleteRatingParams extends Equatable {
  final int id;

  const DeleteRatingParams({required this.id});

  @override
  List<Object> get props => [id];
}

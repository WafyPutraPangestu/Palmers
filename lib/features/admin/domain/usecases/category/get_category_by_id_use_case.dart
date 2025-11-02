import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';
import 'package:palmers/features/category/domain/repositories/category_repository.dart';

class GetCategoryByIdUseCase
    implements UseCase<CategoryDetailEntity, GetCategoryByIdParams> {
  final CategoryRepository repository;

  const GetCategoryByIdUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryDetailEntity>> call(
    GetCategoryByIdParams params,
  ) async {
    return await repository.getCategoryById(params.id);
  }
}

class GetCategoryByIdParams extends Equatable {
  final int id;

  const GetCategoryByIdParams({required this.id});

  @override
  List<Object?> get props => [id];
}

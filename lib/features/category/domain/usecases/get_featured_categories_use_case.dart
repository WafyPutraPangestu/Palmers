import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class GetFeaturedCategoriesUseCase
    implements UseCase<List<CategoryEntity>, GetFeaturedCategoriesParams> {
  final CategoryRepository repository;

  const GetFeaturedCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(
    GetFeaturedCategoriesParams params,
  ) async {
    return await repository.getFeaturedCategories(limit: params.limit);
  }
}

class GetFeaturedCategoriesParams extends Equatable {
  final int limit;

  const GetFeaturedCategoriesParams({this.limit = 8});

  @override
  List<Object?> get props => [limit];
}

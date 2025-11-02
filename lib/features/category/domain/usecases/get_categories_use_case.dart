import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class GetCategoriesUseCase
    implements UseCase<List<CategoryEntity>, GetCategoriesParams> {
  final CategoryRepository repository;

  const GetCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(
    GetCategoriesParams params,
  ) async {
    return await repository.getCategories(
      cursor: params.cursor,
      perPage: params.perPage,
      search: params.search,
      hasProducts: params.hasProducts,
    );
  }
}

class GetCategoriesParams extends Equatable {
  final int? cursor;
  final int perPage;
  final String? search;
  final bool? hasProducts;

  const GetCategoriesParams({
    this.cursor,
    this.perPage = 15,
    this.search,
    this.hasProducts,
  });

  @override
  List<Object?> get props => [cursor, perPage, search, hasProducts];
}

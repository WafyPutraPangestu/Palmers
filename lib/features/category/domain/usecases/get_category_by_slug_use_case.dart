import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/category_detail_entity.dart';
import '../repositories/category_repository.dart';

class GetCategoryBySlugUseCase
    implements UseCase<CategoryDetailEntity, GetCategoryBySlugParams> {
  final CategoryRepository repository;

  const GetCategoryBySlugUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryDetailEntity>> call(
    GetCategoryBySlugParams params,
  ) async {
    return await repository.getCategoryBySlug(
      params.slug,
      cursor: params.cursor,
      perPage: params.perPage,
    );
  }
}

class GetCategoryBySlugParams extends Equatable {
  final String slug;
  final int? cursor;
  final int perPage;

  const GetCategoryBySlugParams({
    required this.slug,
    this.cursor,
    this.perPage = 15,
  });

  @override
  List<Object?> get props => [slug, cursor, perPage];
}

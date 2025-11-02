import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';
import 'package:palmers/features/category/domain/repositories/category_repository.dart';

class CreateCategoryUseCase
    implements UseCase<CategoryDetailEntity, CreateCategoryParams> {
  final CategoryRepository repository;

  const CreateCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryDetailEntity>> call(
    CreateCategoryParams params,
  ) async {
    return await repository.createCategory(params.categoryData, params.image);
  }
}

class CreateCategoryParams extends Equatable {
  final Map<String, dynamic> categoryData;
  final String? image; // path ke file image

  const CreateCategoryParams({required this.categoryData, this.image});

  @override
  List<Object?> get props => [categoryData, image];
}

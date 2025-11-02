import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';
import 'package:palmers/features/category/domain/repositories/category_repository.dart';

class UpdateCategoryUseCase
    implements UseCase<CategoryDetailEntity, UpdateCategoryParams> {
  final CategoryRepository repository;

  const UpdateCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, CategoryDetailEntity>> call(
    UpdateCategoryParams params,
  ) async {
    return await repository.updateCategory(
      params.id,
      params.categoryData,
      params.image,
      params.deleteImage,
    );
  }
}

class UpdateCategoryParams extends Equatable {
  final int id;
  final Map<String, dynamic> categoryData;
  final String? image; // path ke file image
  final bool deleteImage;

  const UpdateCategoryParams({
    required this.id,
    required this.categoryData,
    this.image,
    this.deleteImage = false,
  });

  @override
  List<Object?> get props => [id, categoryData, image, deleteImage];
}

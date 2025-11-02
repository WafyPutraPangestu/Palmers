import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

class UpdateProductUseCase
    implements UseCase<ProductDetailEntity, UpdateProductParams> {
  final AdminProductRepository repository;

  const UpdateProductUseCase(this.repository);

  @override
  Future<Either<Failure, ProductDetailEntity>> call(
    UpdateProductParams params,
  ) async {
    return await repository.updateProduct(
      params.id,
      params.productData,
      params.imagePaths,
      params.deleteImageIds,
    );
  }
}

class UpdateProductParams extends Equatable {
  final String id;
  final Map<String, dynamic> productData;
  final List<String>? imagePaths;
  final List<int>? deleteImageIds;

  const UpdateProductParams({
    required this.id,
    required this.productData,
    this.imagePaths,
    this.deleteImageIds,
  });

  @override
  List<Object?> get props => [id, productData, imagePaths, deleteImageIds];
}

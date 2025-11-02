import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

class CreateProductUseCase
    implements UseCase<ProductDetailEntity, CreateProductParams> {
  final AdminProductRepository repository;

  const CreateProductUseCase(this.repository);

  @override
  Future<Either<Failure, ProductDetailEntity>> call(
    CreateProductParams params,
  ) async {
    return await repository.createProduct(
      params.productData,
      params.imagePaths,
    );
  }
}

class CreateProductParams extends Equatable {
  final Map<String, dynamic> productData;
  final List<String>? imagePaths;

  const CreateProductParams({required this.productData, this.imagePaths});

  @override
  List<Object?> get props => [productData, imagePaths];
}

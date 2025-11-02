import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class GetRelatedProductsUseCase
    implements UseCase<List<ProductEntity>, GetRelatedProductsParams> {
  final ProductRepository repository;

  const GetRelatedProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(
    GetRelatedProductsParams params,
  ) async {
    return await repository.getRelatedProducts(
      productId: params.productId,
      limit: params.limit,
    );
  }
}

class GetRelatedProductsParams extends Equatable {
  final int productId;
  final int limit;

  const GetRelatedProductsParams({required this.productId, this.limit = 4});

  @override
  List<Object?> get props => [productId, limit];
}

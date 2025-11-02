import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class GetFeaturedProductsUseCase
    implements UseCase<List<ProductEntity>, GetFeaturedProductsParams> {
  final ProductRepository repository;

  const GetFeaturedProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(
    GetFeaturedProductsParams params,
  ) async {
    return await repository.getFeaturedProducts(limit: params.limit);
  }
}

class GetFeaturedProductsParams extends Equatable {
  final int limit;

  const GetFeaturedProductsParams({this.limit = 8});

  @override
  List<Object?> get props => [limit];
}

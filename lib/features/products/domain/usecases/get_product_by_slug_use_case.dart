import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/product_repository.dart';

class GetProductBySlugUseCase
    implements UseCase<ProductDetailEntity, GetProductBySlugParams> {
  final ProductRepository repository;

  const GetProductBySlugUseCase(this.repository);

  @override
  Future<Either<Failure, ProductDetailEntity>> call(
    GetProductBySlugParams params,
  ) async {
    return await repository.getProductBySlug(params.slug);
  }
}

class GetProductBySlugParams extends Equatable {
  final String slug;

  const GetProductBySlugParams({required this.slug});

  @override
  List<Object?> get props => [slug];
}

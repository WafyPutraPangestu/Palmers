import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

class GetAdminProductByIdUseCase
    implements UseCase<ProductDetailEntity, GetAdminProductByIdParams> {
  final AdminProductRepository repository;

  const GetAdminProductByIdUseCase(this.repository);

  @override
  Future<Either<Failure, ProductDetailEntity>> call(
    GetAdminProductByIdParams params,
  ) async {
    return await repository.getAdminProductById(params.id);
  }
}

class GetAdminProductByIdParams extends Equatable {
  final String id;

  const GetAdminProductByIdParams({required this.id});

  @override
  List<Object?> get props => [id];
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

class GetAdminProductsUseCase
    implements UseCase<List<ProductEntity>, GetAdminProductsParams> {
  final AdminProductRepository repository;

  const GetAdminProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(
    GetAdminProductsParams params,
  ) async {
    return await repository.getAdminProducts(
      cursor: params.cursor,
      perPage: params.perPage,
      search: params.search,
      categoryId: params.categoryId,
      minPrice: params.minPrice,
      maxPrice: params.maxPrice,
      sortBy: params.sortBy,
      isActive: params.isActive,
      inStock: params.inStock,
    );
  }
}

class GetAdminProductsParams extends Equatable {
  final int? cursor;
  final int perPage;
  final String? search;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final bool? isActive;
  final bool? inStock;

  const GetAdminProductsParams({
    this.cursor,
    this.perPage = 15,
    this.search,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.isActive,
    this.inStock,
  });

  @override
  List<Object?> get props => [
    cursor,
    perPage,
    search,
    categoryId,
    minPrice,
    maxPrice,
    sortBy,
    isActive,
    inStock,
  ];
}

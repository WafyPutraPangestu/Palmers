import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/product_repository.dart';

class GetProductsUseCase
    implements UseCase<List<ProductEntity>, GetProductsParams> {
  final ProductRepository repository;

  const GetProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(
    GetProductsParams params,
  ) async {
    return await repository.getProducts(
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

class GetProductsParams extends Equatable {
  final int? cursor;
  final int perPage;
  final String? search;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final bool? isActive;
  final bool? inStock;

  const GetProductsParams({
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

import 'package:dartz/dartz.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import '../../../../core/errors/failure.dart';
import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts({
    int? cursor,
    int perPage = 15,
    String? search,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    bool? isActive,
    bool? inStock,
  });

  Future<Either<Failure, List<ProductEntity>>> getFeaturedProducts({
    int limit = 8,
  });

  Future<Either<Failure, ProductDetailEntity>> getProductBySlug(String slug);

  Future<Either<Failure, List<ProductEntity>>> getRelatedProducts({
    required int productId,
    int limit = 4,
  });
}

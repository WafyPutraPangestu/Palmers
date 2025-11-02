import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';

abstract class AdminProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getAdminProducts({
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

  Future<Either<Failure, ProductDetailEntity>> getAdminProductById(String id);

  Future<Either<Failure, ProductDetailEntity>> createProduct(
    Map<String, dynamic> productData,
    List<String>? imagePaths,
  );

  Future<Either<Failure, ProductDetailEntity>> updateProduct(
    String id,
    Map<String, dynamic> productData,
    List<String>? imagePaths,
    List<int>? deleteImageIds,
  );

  Future<Either<Failure, bool>> deleteProduct(String id);
}

import 'package:dartz/dartz.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  const ProductRepositoryImpl({required this.remoteDataSource});

  @override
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
  }) async {
    try {
      final result = await remoteDataSource.getProducts(
        cursor: cursor,
        perPage: perPage,
        search: search,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
        sortBy: sortBy,
        isActive: isActive,
        inStock: inStock,
      );

      if (result.success) {
        final entities = result.data.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching products: $e');
      return Left(ServerFailure('Gagal mengambil data produk'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getFeaturedProducts({
    int limit = 8,
  }) async {
    try {
      final result = await remoteDataSource.getFeaturedProducts(limit: limit);

      if (result.success && result.data != null) {
        final entities = result.data!.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Gagal mengambil produk unggulan'));
    }
  }

  @override
  Future<Either<Failure, ProductDetailEntity>> getProductBySlug(
    String slug,
  ) async {
    try {
      final result = await remoteDataSource.getProductBySlug(slug);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching product detail: $e');
      return Left(ServerFailure('Gagal mengambil detail produk'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getRelatedProducts({
    required int productId,
    int limit = 4,
  }) async {
    try {
      final result = await remoteDataSource.getRelatedProducts(
        productId: productId,
        limit: limit,
      );

      if (result.success && result.data != null) {
        final entities = result.data!.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching related products: $e');
      return Left(ServerFailure('Gagal mengambil produk terkait'));
    }
  }
}

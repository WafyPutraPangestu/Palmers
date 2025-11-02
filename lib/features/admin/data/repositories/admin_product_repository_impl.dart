import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/app_error.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/admin/data/datasources/admin_product_remote_data_source.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';

class AdminProductRepositoryImpl implements AdminProductRepository {
  final AdminProductRemoteDataSource remoteDataSource;

  const AdminProductRepositoryImpl({required this.remoteDataSource});

  @override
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
  }) async {
    try {
      final result = await remoteDataSource.getAdminProducts(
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
    } on ValidationError catch (e) {
      AppLogger.error(
        'Admin products validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Admin products error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching admin products: $e');
      return Left(ServerFailure('Gagal mengambil data produk'));
    }
  }

  @override
  Future<Either<Failure, ProductDetailEntity>> getAdminProductById(
    String id,
  ) async {
    try {
      final result = await remoteDataSource.getAdminProductById(id);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Admin product detail validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Admin product detail error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error fetching admin product detail: $e');
      return Left(ServerFailure('Gagal mengambil detail produk'));
    }
  }

  @override
  Future<Either<Failure, ProductDetailEntity>> createProduct(
    Map<String, dynamic> productData,
    List<String>? imagePaths,
  ) async {
    try {
      final result = await remoteDataSource.createProduct(
        productData,
        imagePaths,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Create product validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Create product error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error creating product: $e');
      return Left(ServerFailure('Gagal membuat produk'));
    }
  }

  @override
  Future<Either<Failure, ProductDetailEntity>> updateProduct(
    String id,
    Map<String, dynamic> productData,
    List<String>? imagePaths,
    List<int>? deleteImageIds,
  ) async {
    try {
      final result = await remoteDataSource.updateProduct(
        id,
        productData,
        imagePaths,
        deleteImageIds,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Update product validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Update product error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error updating product: $e');
      return Left(ServerFailure('Gagal memperbarui produk'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteProduct(String id) async {
    try {
      final result = await remoteDataSource.deleteProduct(id);

      if (result.success) {
        return const Right(true);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Delete product validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Delete product error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.logger.e('Error deleting product: $e');
      return Left(ServerFailure('Gagal menghapus produk'));
    }
  }
}

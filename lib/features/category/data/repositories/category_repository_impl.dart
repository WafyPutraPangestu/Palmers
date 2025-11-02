import 'package:dartz/dartz.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/category/domain/entities/category_detail_entity.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  const CategoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories({
    int? cursor,
    int perPage = 15,
    String? search,
    bool? hasProducts,
  }) async {
    try {
      final result = await remoteDataSource.getCategories(
        cursor: cursor,
        perPage: perPage,
        search: search,
        hasProducts: hasProducts,
      );

      if (result.success) {
        final entities = result.data.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Category validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Category error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Category unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil data kategori'));
    }
  }

  @override
  Future<Either<Failure, CategoryDetailEntity>> getCategoryById(int id) async {
    try {
      final result = await remoteDataSource.getCategoryById(id);

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Category detail validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Category detail error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Category detail unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil detail kategori'));
    }
  }

  Future<Either<Failure, CategoryDetailEntity>> createCategory(
    Map<String, dynamic> categoryData,
    String? imagePath,
  ) async {
    try {
      final result = await remoteDataSource.createCategory(
        categoryData,
        imagePath,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Create category validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Create category error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Create category unexpected error: $e');
      return Left(ServerFailure('Gagal menambahkan kategori'));
    }
  }

  @override
  Future<Either<Failure, CategoryDetailEntity>> updateCategory(
    int id,
    Map<String, dynamic> categoryData,
    String? imagePath,
    bool deleteImage,
  ) async {
    try {
      final result = await remoteDataSource.updateCategory(
        id,
        categoryData,
        imagePath,
        deleteImage,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Update category validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Update category error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Update category unexpected error: $e');
      return Left(ServerFailure('Gagal memperbarui kategori'));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCategory(int id) async {
    try {
      final result = await remoteDataSource.deleteCategory(id);

      if (result.success) {
        return const Right(true);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Delete category validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Delete category error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Delete category unexpected error: $e');
      return Left(ServerFailure('Gagal menghapus kategori'));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getFeaturedCategories({
    int limit = 8,
  }) async {
    try {
      final result = await remoteDataSource.getFeaturedCategories(limit: limit);

      if (result.success && result.data != null) {
        final entities = result.data!.map((model) => model.toEntity()).toList();
        return Right(entities);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Featured categories validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Featured categories error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Featured categories unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil kategori unggulan'));
    }
  }

  @override
  Future<Either<Failure, CategoryDetailEntity>> getCategoryBySlug(
    String slug, {
    int? cursor,
    int perPage = 15,
  }) async {
    try {
      final result = await remoteDataSource.getCategoryBySlug(
        slug,
        cursor: cursor,
        perPage: perPage,
      );

      if (result.success && result.data != null) {
        final entity = result.data!.toEntity();
        return Right(entity);
      } else {
        return Left(ServerFailure(result.message));
      }
    } on ValidationError catch (e) {
      AppLogger.error(
        'Category by slug validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Category by slug error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Category by slug unexpected error: $e');
      return Left(ServerFailure('Gagal mengambil detail kategori'));
    }
  }
}

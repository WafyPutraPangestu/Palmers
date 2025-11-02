import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/category_entity.dart';
import '../entities/category_detail_entity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories({
    int? cursor,
    int perPage = 15,
    String? search,
    bool? hasProducts,
  });

  Future<Either<Failure, List<CategoryEntity>>> getFeaturedCategories({
    int limit = 8,
  });

  // Method baru untuk category show
  Future<Either<Failure, CategoryDetailEntity>> getCategoryBySlug(
    String slug, {
    int? cursor,
    int perPage = 15,
  });
  Future<Either<Failure, CategoryDetailEntity>> getCategoryById(int id);
  Future<Either<Failure, CategoryDetailEntity>> createCategory(
    Map<String, dynamic> categoryData,
    String? imagePath,
  );
  Future<Either<Failure, CategoryDetailEntity>> updateCategory(
    int id,
    Map<String, dynamic> categoryData,
    String? imagePath,
    bool deleteImage,
  );
  Future<Either<Failure, bool>> deleteCategory(int id);
}

import 'package:dio/dio.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/category/data/models/category_detail_model.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<PaginatedApiResponse<CategoryModel>> getCategories({
    int? cursor,
    int perPage = 15,
    String? search,
    bool? hasProducts,
  });
  Future<ApiResponse<List<CategoryModel>>> getFeaturedCategories({
    int limit = 8,
  });
  Future<ApiResponse<CategoryDetailModel>> getCategoryBySlug(
    String slug, {
    int? cursor,
    int perPage = 15,
  });
  Future<ApiResponse<CategoryDetailModel>> getCategoryById(int id);
  Future<ApiResponse<CategoryDetailModel>> createCategory(
    Map<String, dynamic> categoryData,
    String? imagePath,
  );
  Future<ApiResponse<CategoryDetailModel>> updateCategory(
    int id,
    Map<String, dynamic> categoryData,
    String? imagePath,
    bool deleteImage,
  );
  Future<ApiResponse<void>> deleteCategory(int id);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final ApiClient apiClient;
  const CategoryRemoteDataSourceImpl(this.apiClient);
  @override
  Future<PaginatedApiResponse<CategoryModel>> getCategories({
    int? cursor,
    int perPage = 15,
    String? search,
    bool? hasProducts,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
      if (search != null && search.isNotEmpty) 'search': search,
      if (hasProducts != null) 'has_products': hasProducts,
    };
    final response = await apiClient.get(
      '/categories',
      queryParameters: queryParams,
    );
    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => CategoryModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<List<CategoryModel>>> getFeaturedCategories({
    int limit = 8,
  }) async {
    final response = await apiClient.get(
      '/categories/featured',
      queryParameters: {'limit': limit},
    );
    return ApiResponse.fromJson(response.data, (data) {
      final list = data as List;
      return list.map((item) => CategoryModel.fromJson(item)).toList();
    });
  }

  @override
  Future<ApiResponse<CategoryDetailModel>> getCategoryBySlug(
    String slug, {
    int? cursor,
    int perPage = 15,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
    };
    final response = await apiClient.get(
      '/categories/$slug',
      queryParameters: queryParams,
    );
    return ApiResponse.fromJson(
      response.data,
      (data) => CategoryDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CategoryDetailModel>> getCategoryById(int id) async {
    final response = await apiClient.get('/admin/categories/$id');
    return ApiResponse.fromJson(
      response.data,
      (data) => CategoryDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CategoryDetailModel>> createCategory(
    Map<String, dynamic> categoryData,
    String? imagePath,
  ) async {
    dynamic requestData;
    if (imagePath != null) {
      requestData = FormData.fromMap({
        ...categoryData,
        'image': await MultipartFile.fromFile(imagePath),
      });
    } else {
      requestData = categoryData;
    }
    final response = await apiClient.post(
      '/admin/categories',
      data: requestData,
    );
    return ApiResponse.fromJson(
      response.data,
      (data) => CategoryDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CategoryDetailModel>> updateCategory(
    int id,
    Map<String, dynamic> categoryData,
    String? imagePath,
    bool deleteImage,
  ) async {
    final formDataMap = {
      ...categoryData,
      '_method': 'PATCH',
      'delete_image': deleteImage ? '1' : '0',
    };

    if (imagePath != null) {
      formDataMap['image'] = await MultipartFile.fromFile(imagePath);
    }

    final requestData = FormData.fromMap(formDataMap);

    final response = await apiClient.post(
      '/admin/categories/$id',
      data: requestData,
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => CategoryDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<void>> deleteCategory(int id) async {
    final response = await apiClient.delete('/admin/categories/$id');
    return ApiResponse.fromJson(response.data, null);
  }
}

import 'package:dio/dio.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/products/data/models/product_model.dart';
import 'package:palmers/features/products/data/models/product_detail_model.dart';

abstract class AdminProductRemoteDataSource {
  Future<PaginatedApiResponse<ProductModel>> getAdminProducts({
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

  Future<ApiResponse<ProductDetailModel>> getAdminProductById(String id);

  Future<ApiResponse<ProductDetailModel>> createProduct(
    Map<String, dynamic> productData,
    List<String>? imagePaths,
  );

  Future<ApiResponse<ProductDetailModel>> updateProduct(
    String id,
    Map<String, dynamic> productData,
    List<String>? imagePaths,
    List<int>? deleteImageIds,
  );

  Future<ApiResponse<void>> deleteProduct(String id);
}

class AdminProductRemoteDataSourceImpl implements AdminProductRemoteDataSource {
  final ApiClient apiClient;

  const AdminProductRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<ProductModel>> getAdminProducts({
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
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null) 'category_id': categoryId,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (sortBy != null) 'sort_by': sortBy,
      if (isActive != null) 'is_active': isActive,
      if (inStock != null) 'in_stock': inStock,
    };

    final response = await apiClient.get(
      '/admin/products',
      queryParameters: queryParams,
    );

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => ProductModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<ProductDetailModel>> getAdminProductById(String id) async {
    final response = await apiClient.get('/admin/products/$id');
    return ApiResponse.fromJson(
      response.data,
      (data) => ProductDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<ProductDetailModel>> createProduct(
    Map<String, dynamic> productData,
    List<String>? imagePaths,
  ) async {
    dynamic requestData;
    if (imagePaths != null && imagePaths.isNotEmpty) {
      final formDataMap = Map<String, dynamic>.from(<String, dynamic>{
        ...productData,
        'is_active': productData['is_active'] ? '1' : '0',
      });

      for (int i = 0; i < imagePaths.length; i++) {
        formDataMap['images[$i]'] = await MultipartFile.fromFile(imagePaths[i]);
      }

      requestData = FormData.fromMap(formDataMap);
    } else {
      requestData = productData;
    }

    final response = await apiClient.post('/admin/products', data: requestData);

    return ApiResponse.fromJson(
      response.data,
      (data) => ProductDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<ProductDetailModel>> updateProduct(
    String id,
    Map<String, dynamic> productData,
    List<String>? imagePaths,
    List<int>? deleteImageIds,
  ) async {
    final formDataMap = {
      ...productData,
      'is_active': productData['is_active'] ? '1' : '0',
      '_method': 'PATCH',
    };

    if (deleteImageIds != null && deleteImageIds.isNotEmpty) {
      for (int i = 0; i < deleteImageIds.length; i++) {
        formDataMap['delete_images[$i]'] = deleteImageIds[i];
      }
    }

    if (imagePaths != null && imagePaths.isNotEmpty) {
      for (int i = 0; i < imagePaths.length; i++) {
        formDataMap['images[$i]'] = await MultipartFile.fromFile(imagePaths[i]);
      }
    }

    final requestData = FormData.fromMap(formDataMap);

    final response = await apiClient.post(
      '/admin/products/$id',
      data: requestData,
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => ProductDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<void>> deleteProduct(String id) async {
    final response = await apiClient.delete('/admin/products/$id');
    return ApiResponse.fromJson(response.data, null);
  }
}

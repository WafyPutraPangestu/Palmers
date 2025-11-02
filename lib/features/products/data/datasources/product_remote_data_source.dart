import 'package:palmers/features/products/data/models/product_detail_model.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<PaginatedApiResponse<ProductModel>> getProducts({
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

  Future<ApiResponse<List<ProductModel>>> getFeaturedProducts({int limit = 8});

  Future<ApiResponse<ProductDetailModel>> getProductBySlug(String slug);

  Future<ApiResponse<List<ProductModel>>> getRelatedProducts({
    required int productId,
    int limit = 4,
  });
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final ApiClient apiClient;

  const ProductRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<ProductModel>> getProducts({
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
      '/products',
      queryParameters: queryParams,
    );

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => ProductModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<List<ProductModel>>> getFeaturedProducts({
    int limit = 8,
  }) async {
    final response = await apiClient.get(
      '/products/featured',
      queryParameters: {'limit': limit},
    );

    return ApiResponse.fromJson(response.data, (data) {
      final list = data as List;
      return list.map((item) => ProductModel.fromJson(item)).toList();
    });
  }

  @override
  Future<ApiResponse<ProductDetailModel>> getProductBySlug(String slug) async {
    final response = await apiClient.get('/products/$slug');

    return ApiResponse.fromJson(
      response.data,
      (data) => ProductDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<List<ProductModel>>> getRelatedProducts({
    required int productId,
    int limit = 4,
  }) async {
    final response = await apiClient.get(
      '/products/$productId/related',
      queryParameters: {'limit': limit},
    );

    return ApiResponse.fromJson(response.data, (data) {
      final list = data as List;
      return list.map((item) => ProductModel.fromJson(item)).toList();
    });
  }
}

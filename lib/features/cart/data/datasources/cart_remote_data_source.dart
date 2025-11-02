// features/cart/data/datasources/cart_remote_data_source.dart
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<PaginatedApiResponse<CartItemModel>> getCartItems({
    int? cursor,
    int perPage = 15,
  });

  Future<ApiResponse<CartSummaryModel>> getCartSummary();

  Future<ApiResponse<CartItemModel>> addToCart({
    required int productId,
    required int quantity,
  });

  Future<ApiResponse<CartSummaryModel>> updateCartItem({
    required int productId,
    required int quantity,
  });

  Future<ApiResponse<CartSummaryModel>> removeFromCart(int productId);

  Future<ApiResponse<CartSummaryModel>> clearCart();
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final ApiClient apiClient;

  const CartRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<CartItemModel>> getCartItems({
    int? cursor,
    int perPage = 15,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
    };

    final response = await apiClient.get('/cart', queryParameters: queryParams);

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => CartItemModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<CartSummaryModel>> getCartSummary() async {
    final response = await apiClient.get('/cart/summary');

    return ApiResponse.fromJson(
      response.data,
      (data) => CartSummaryModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CartItemModel>> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final response = await apiClient.post(
      '/cart/items',
      data: {'product_id': productId, 'quantity': quantity},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => CartItemModel.fromJson(data['cart_item']),
    );
  }

  @override
  Future<ApiResponse<CartSummaryModel>> updateCartItem({
    required int productId,
    required int quantity,
  }) async {
    final response = await apiClient.patch(
      '/cart/items/$productId',
      data: {'quantity': quantity},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => CartSummaryModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CartSummaryModel>> removeFromCart(int productId) async {
    final response = await apiClient.delete('/cart/items/$productId');

    return ApiResponse.fromJson(
      response.data,
      (data) => CartSummaryModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CartSummaryModel>> clearCart() async {
    final response = await apiClient.delete('/cart/clear');

    return ApiResponse.fromJson(
      response.data,
      (data) => CartSummaryModel.fromJson(data),
    );
  }
}

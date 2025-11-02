import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/order_model.dart';
import '../models/order_detail_model.dart';
import '../models/resume_payment_model.dart';

abstract class OrderRemoteDataSource {
  Future<PaginatedApiResponse<OrderModel>> getOrders({
    int? cursor,
    int perPage = 15,
  });

  Future<ApiResponse<OrderDetailModel>> getOrderById(int orderId);

  Future<ApiResponse<ResumePaymentModel>> resumePayment(int orderId);

  Future<ApiResponse<Map<String, dynamic>>> getOrderTracking(int orderId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final ApiClient apiClient;

  const OrderRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<OrderModel>> getOrders({
    int? cursor,
    int perPage = 15,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
    };

    final response = await apiClient.get(
      '/orders',
      queryParameters: queryParams,
    );

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => OrderModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<OrderDetailModel>> getOrderById(int orderId) async {
    final response = await apiClient.get('/orders/$orderId');

    return ApiResponse.fromJson(
      response.data,
      (data) => OrderDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<ResumePaymentModel>> resumePayment(int orderId) async {
    final response = await apiClient.post('/orders/$orderId/resume-payment');

    return ApiResponse.fromJson(
      response.data,
      (data) => ResumePaymentModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getOrderTracking(
    int orderId,
  ) async {
    final response = await apiClient.get('/orders/$orderId/track');

    return ApiResponse.fromJson(
      response.data,
      (data) => data as Map<String, dynamic>,
    );
  }
}

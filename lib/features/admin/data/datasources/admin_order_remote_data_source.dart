import 'package:dio/dio.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/orders/data/models/order_model.dart';
import 'package:palmers/features/orders/data/models/order_detail_model.dart';

abstract class AdminOrderRemoteDataSource {
  Future<PaginatedApiResponse<OrderModel>> getAdminOrders({
    int? cursor,
    int perPage = 15,
    String? search,
    String? status,
    String? dateFrom,
    String? dateTo,
    int? userId,
  });

  Future<ApiResponse<OrderDetailModel>> getAdminOrderById(String id);

  Future<ApiResponse<OrderDetailModel>> updateOrderStatus(
    String id,
    String status,
  );

  Future<ApiResponse<List<int>>> exportOrdersPdf(Map<String, dynamic> filters);

  Future<ApiResponse<Map<String, dynamic>>> getOrderStatistics();

  Future<ApiResponse<List<Map<String, dynamic>>>> getStatusOptions();

  Future<ApiResponse<List<Map<String, dynamic>>>> getUserOptions();
}

class AdminOrderRemoteDataSourceImpl implements AdminOrderRemoteDataSource {
  final ApiClient apiClient;

  const AdminOrderRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<OrderModel>> getAdminOrders({
    int? cursor,
    int perPage = 15,
    String? search,
    String? status,
    String? dateFrom,
    String? dateTo,
    int? userId,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
      if (dateFrom != null && dateFrom.isNotEmpty) 'date_from': dateFrom,
      if (dateTo != null && dateTo.isNotEmpty) 'date_to': dateTo,
      if (userId != null) 'user_id': userId,
    };

    final response = await apiClient.get(
      '/admin/orders',
      queryParameters: queryParams,
    );

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => OrderModel.fromJson(json),
    );
  }

  @override
  Future<ApiResponse<OrderDetailModel>> getAdminOrderById(String id) async {
    final response = await apiClient.get('/admin/orders/$id');
    return ApiResponse.fromJson(
      response.data,
      (data) => OrderDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<OrderDetailModel>> updateOrderStatus(
    String id,
    String status,
  ) async {
    final response = await apiClient.patch(
      '/admin/orders/$id/status',
      data: {'status': status},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => OrderDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<List<int>>> exportOrdersPdf(
    Map<String, dynamic> filters,
  ) async {
    final response = await apiClient.post(
      '/admin/orders/export-pdf',
      data: filters,
      options: Options(
        responseType: ResponseType.bytes,
        validateStatus: (status) => status! < 500,
      ),
    );

    if (response.statusCode == 200) {
      return ApiResponse<List<int>>(
        success: true,
        message: 'PDF berhasil diexport',
        data: response.data.cast<int>(),
      );
    } else {
      String errorMessage = 'Gagal mengexport PDF';
      try {
        final errorData = response.data;
        if (errorData is Map<String, dynamic>) {
          errorMessage = errorData['message'] ?? errorMessage;
        }
      } catch (e) {}

      return ApiResponse<List<int>>(success: false, message: errorMessage);
    }
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getOrderStatistics() async {
    final response = await apiClient.get('/admin/orders/statistics');
    return ApiResponse.fromJson(
      response.data,
      (data) => data as Map<String, dynamic>,
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getStatusOptions() async {
    final response = await apiClient.get('/admin/orders/status-options');
    return ApiResponse.fromJson(
      response.data,
      (data) => List<Map<String, dynamic>>.from(data),
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getUserOptions() async {
    final response = await apiClient.get('/admin/orders/users');
    return ApiResponse.fromJson(
      response.data,
      (data) => List<Map<String, dynamic>>.from(data),
    );
  }
}

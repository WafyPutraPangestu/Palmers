import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/payment_model.dart';

abstract class PaymentRemoteDataSource {
  Future<ApiResponse<PaymentStatusModel>> updatePaymentStatus({
    required int orderId,
    required String transactionStatus,
    Map<String, dynamic>? midtransResult,
  });

  Future<ApiResponse<PaymentStatusModel>> getPaymentStatus(int orderId);
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final ApiClient apiClient;

  const PaymentRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ApiResponse<PaymentStatusModel>> updatePaymentStatus({
    required int orderId,
    required String transactionStatus,
    Map<String, dynamic>? midtransResult,
  }) async {
    final response = await apiClient.post(
      '/payment/callback',
      data: {
        'order_id': orderId,
        'transaction_status': transactionStatus,
        if (midtransResult != null) 'midtrans_result': midtransResult,
      },
    );

    return ApiResponse.fromJson(response.data, (data) {
      return PaymentStatusModel.fromJson(data);
    });
  }

  @override
  Future<ApiResponse<PaymentStatusModel>> getPaymentStatus(int orderId) async {
    final response = await apiClient.get(
      '/payment/status',
      queryParameters: {'order_id': orderId},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => PaymentStatusModel.fromJson(data as Map<String, dynamic>),
    );
  }
}

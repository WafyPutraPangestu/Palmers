import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/checkout_model.dart';

abstract class CheckoutRemoteDataSource {
  Future<ApiResponse<ShippingModel>> calculateShipping(int addressId);

  Future<ApiResponse<CheckoutResultModel>> processCheckout({
    required List<int> selectedItemIds,
    required int addressId,
  });
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final ApiClient apiClient;

  const CheckoutRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ApiResponse<ShippingModel>> calculateShipping(int addressId) async {
    final response = await apiClient.post(
      '/payment/calculate-shipping',
      data: {'address_id': addressId},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => ShippingModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<CheckoutResultModel>> processCheckout({
    required List<int> selectedItemIds,
    required int addressId,
  }) async {
    final response = await apiClient.post(
      '/payment/checkout',
      data: {'selected_items': selectedItemIds, 'address_id': addressId},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => CheckoutResultModel.fromJson(data),
    );
  }
}

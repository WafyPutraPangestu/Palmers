// data/datasources/address_remote_data_source.dart
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/address_model.dart';
import '../models/address_detail_model.dart';

abstract class AddressRemoteDataSource {
  Future<ApiResponse<List<AddressModel>>> getAddresses();

  Future<ApiResponse<AddressDetailModel>> getAddressById(int id);

  Future<ApiResponse<AddressDetailModel>> createAddress(
    Map<String, dynamic> addressData,
  );

  Future<ApiResponse<AddressDetailModel>> updateAddress(
    int id,
    Map<String, dynamic> addressData,
  );

  Future<ApiResponse<void>> deleteAddress(int id);

  Future<ApiResponse<AddressDetailModel>> setDefaultAddress(int id);
}

class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  final ApiClient apiClient;

  const AddressRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ApiResponse<List<AddressModel>>> getAddresses() async {
    final response = await apiClient.get('/addresses');

    return ApiResponse.fromJson(response.data, (data) {
      final list = data as List;
      return list.map((item) => AddressModel.fromJson(item)).toList();
    });
  }

  @override
  Future<ApiResponse<AddressDetailModel>> getAddressById(int id) async {
    final response = await apiClient.get('/addresses/$id');

    return ApiResponse.fromJson(
      response.data,
      (data) => AddressDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<AddressDetailModel>> createAddress(
    Map<String, dynamic> addressData,
  ) async {
    final response = await apiClient.post('/addresses', data: addressData);

    return ApiResponse.fromJson(
      response.data,
      (data) => AddressDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<AddressDetailModel>> updateAddress(
    int id,
    Map<String, dynamic> addressData,
  ) async {
    final response = await apiClient.patch('/addresses/$id', data: addressData);

    return ApiResponse.fromJson(
      response.data,
      (data) => AddressDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<void>> deleteAddress(int id) async {
    final response = await apiClient.delete('/addresses/$id');

    return ApiResponse.fromJson(response.data, null);
  }

  @override
  Future<ApiResponse<AddressDetailModel>> setDefaultAddress(int id) async {
    final response = await apiClient.patch('/addresses/$id/set-default');

    return ApiResponse.fromJson(
      response.data,
      (data) => AddressDetailModel.fromJson(data),
    );
  }
}

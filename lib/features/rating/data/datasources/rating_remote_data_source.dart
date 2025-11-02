import 'package:dio/dio.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/core/network/api_response.dart';
import 'package:palmers/features/rating/data/models/rating_model.dart';
import 'package:palmers/features/rating/data/models/rating_detail_model.dart';
import 'package:palmers/features/rating/data/models/rating_eligibility_model.dart';

abstract class RatingRemoteDataSource {
  Future<PaginatedApiResponse<RatingModel>> getUserRatings({
    int? cursor,
    int perPage = 15,
  });

  Future<PaginatedApiResponse<RatingModel>> getProductRatings({
    required int productId,
    int? cursor,
    int perPage = 15,
  });

  Future<ApiResponse<RatingDetailModel>> getRatingById(int id);
  Future<ApiResponse<RatingDetailModel>> getUserRatingForProduct(int productId);
  Future<ApiResponse<RatingDetailModel>> createRating(
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  );
  Future<ApiResponse<RatingDetailModel>> updateRating(
    int id,
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  );
  Future<ApiResponse<void>> deleteRating(int id);
  Future<ApiResponse<RatingEligibilityModel>> checkRatingEligibility(
    int productId,
  );
}

class RatingRemoteDataSourceImpl implements RatingRemoteDataSource {
  final ApiClient apiClient;

  const RatingRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PaginatedApiResponse<RatingModel>> getUserRatings({
    int? cursor,
    int perPage = 15,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
    };

    final response = await apiClient.get(
      '/ratings',
      queryParameters: queryParams,
    );

    return PaginatedApiResponse.fromJson(
      response.data,
      (json) => RatingModel.fromJson(json),
    );
  }

  @override
  Future<PaginatedApiResponse<RatingModel>> getProductRatings({
    required int productId,
    int? cursor,
    int perPage = 15,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      if (cursor != null) 'cursor': cursor,
    };

    final response = await apiClient.get(
      '/products/$productId/ratings',
      queryParameters: queryParams,
    );

    final responseData = response.data;
    if (responseData['data'] != null &&
        responseData['data']['ratings'] != null) {
      final modifiedResponse = {
        'success': responseData['success'],
        'message': responseData['message'],
        'data': responseData['data']['ratings'],
        'pagination':
            responseData['pagination'] ?? responseData['data']['pagination'],
      };

      return PaginatedApiResponse.fromJson(
        modifiedResponse,
        (json) => RatingModel.fromJson(json),
      );
    } else {
      return PaginatedApiResponse.fromJson(
        responseData,
        (json) => RatingModel.fromJson(json),
      );
    }
  }

  @override
  Future<ApiResponse<RatingDetailModel>> getRatingById(int id) async {
    final response = await apiClient.get('/ratings/$id');
    return ApiResponse.fromJson(
      response.data,
      (data) => RatingDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<RatingDetailModel>> getUserRatingForProduct(
    int productId,
  ) async {
    final response = await apiClient.get('/products/$productId/my-rating');
    return ApiResponse.fromJson(
      response.data,
      (data) => RatingDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<RatingDetailModel>> createRating(
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  ) async {
    final formDataMap = <String, dynamic>{...ratingData};

    if (imagePaths.isNotEmpty) {
      final images = <MultipartFile>[];
      for (final path in imagePaths) {
        images.add(await MultipartFile.fromFile(path));
      }
      formDataMap['images[]'] = images;
    }

    final requestData = FormData.fromMap(formDataMap);
    final response = await apiClient.post('/ratings', data: requestData);

    return ApiResponse.fromJson(
      response.data,
      (data) => RatingDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<RatingDetailModel>> updateRating(
    int id,
    Map<String, dynamic> ratingData,
    List<String> imagePaths,
  ) async {
    final formDataMap = <String, dynamic>{...ratingData, '_method': 'PATCH'};

    if (imagePaths.isNotEmpty) {
      final images = <MultipartFile>[];
      for (final path in imagePaths) {
        images.add(await MultipartFile.fromFile(path));
      }
      formDataMap['images[]'] = images;
    }

    final requestData = FormData.fromMap(formDataMap);
    final response = await apiClient.post('/ratings/$id', data: requestData);

    return ApiResponse.fromJson(
      response.data,
      (data) => RatingDetailModel.fromJson(data),
    );
  }

  @override
  Future<ApiResponse<void>> deleteRating(int id) async {
    final response = await apiClient.delete('/ratings/$id');
    return ApiResponse.fromJson(response.data, null);
  }

  @override
  Future<ApiResponse<RatingEligibilityModel>> checkRatingEligibility(
    int productId,
  ) async {
    final response = await apiClient.post(
      '/ratings/check-eligibility',
      data: {'product_id': productId},
    );

    return ApiResponse.fromJson(
      response.data,
      (data) => RatingEligibilityModel.fromJson(data),
    );
  }
}

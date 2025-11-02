import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/auth/data/models/auth_response_model.dart';
import 'package:palmers/features/auth/data/models/user_model.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:palmers/core/network/api_response.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(LoginParams params);
  Future<UserModel> register(RegisterParams params);
  Future<void> logout();
  Future<UserModel> getCurrentUser();
  Future<void> forgotPassword(ForgotPasswordParams params);
  Future<void> resetPassword(ResetPasswordParams params);
  Future<void> verifyEmail();
  Future<void> resendVerification();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  const AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<UserModel> login(LoginParams params) async {
    final response = await apiClient.post('/auth/login', data: params.toJson());

    final authResponse = AuthResponseModel.fromJson(response.data);

    if (!authResponse.success) {
      throw Exception(authResponse.message);
    }

    if (authResponse.user == null || authResponse.token == null) {
      throw Exception('Data user atau token tidak ditemukan');
    }

    return UserModel(
      id: authResponse.user!.id,
      name: authResponse.user!.name,
      email: authResponse.user!.email,
      role: authResponse.user!.role,
      emailVerifiedAt: authResponse.user!.emailVerifiedAt,
      hasPassword: authResponse.user!.hasPassword,
      hasSocialLogin: authResponse.user!.hasSocialLogin,
      socialProvider: authResponse.user!.socialProvider,
      profile: authResponse.user!.profile,
      createdAt: authResponse.user!.createdAt,
      updatedAt: authResponse.user!.updatedAt,
      token: authResponse.token,
    );
  }

  @override
  Future<UserModel> register(RegisterParams params) async {
    final response = await apiClient.post(
      '/auth/register',
      data: params.toJson(),
    );

    final authResponse = AuthResponseModel.fromJson(response.data);

    if (!authResponse.success) {
      throw Exception(authResponse.message);
    }

    if (authResponse.user == null) {
      throw Exception('Data user tidak ditemukan');
    }

    return authResponse.user!;
  }

  @override
  Future<void> logout() async {
    final response = await apiClient.post('/auth/logout');

    final apiResponse = ApiResponse.fromJson(response.data, null);

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await apiClient.get('/auth/me');

    final apiResponse = ApiResponse.fromJson(
      response.data,
      (data) => UserModel.fromJson(data),
    );

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }

    if (apiResponse.data == null) {
      throw Exception('Data user tidak ditemukan');
    }

    return apiResponse.data!;
  }

  @override
  Future<void> forgotPassword(ForgotPasswordParams params) async {
    final response = await apiClient.post(
      '/auth/forgot-password',
      data: params.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(response.data, null);

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }
  }

  @override
  Future<void> resetPassword(ResetPasswordParams params) async {
    final response = await apiClient.post(
      '/auth/reset-password',
      data: params.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(response.data, null);

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }
  }

  @override
  Future<void> verifyEmail() async {
    final response = await apiClient.post('/auth/verify-email');

    final apiResponse = ApiResponse.fromJson(response.data, null);

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }
  }

  @override
  Future<void> resendVerification() async {
    final response = await apiClient.post('/auth/resend-verification');

    final apiResponse = ApiResponse.fromJson(response.data, null);

    if (!apiResponse.success) {
      throw Exception(apiResponse.message);
    }
  }
}

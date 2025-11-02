import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:palmers/core/utils/app_logger.dart';

import '../../config/app_config.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_shouldSkipAuth(options.path)) {
      return handler.next(options);
    }

    final accessToken = await _secureStorage.read(
      key: AppConfig.accessTokenKey,
    );
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refreshed = await _refreshToken();
      if (refreshed) {
        final response = await _retry(err.requestOptions);
        return handler.resolve(response);
      } else {
        await _clearTokens();
      }
    }

    handler.next(err);
  }

  bool _shouldSkipAuth(String path) {
    final skipPaths = [
      '/auth/login',
      '/auth/register',
      '/auth/refresh',
      '/auth/forgot-password',
    ];
    return skipPaths.any((skipPath) => path.contains(skipPath));
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(
        key: AppConfig.refreshTokenKey,
      );
      if (refreshToken == null) return false;

      final dio = Dio();
      final response = await dio.post(
        '${AppConfig.fullApiUrl}/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await _secureStorage.write(
          key: AppConfig.accessTokenKey,
          value: data['access_token'],
        );
        if (data['refresh_token'] != null) {
          await _secureStorage.write(
            key: AppConfig.refreshTokenKey,
            value: data['refresh_token'],
          );
        }
        return true;
      }
    } catch (e) {
      AppLogger.error('Failed to refresh token: $e');
    }
    return false;
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final dio = Dio();
    final accessToken = await _secureStorage.read(
      key: AppConfig.accessTokenKey,
    );

    requestOptions.headers['Authorization'] = 'Bearer $accessToken';

    return dio.fetch(requestOptions);
  }

  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: AppConfig.accessTokenKey);
    await _secureStorage.delete(key: AppConfig.refreshTokenKey);
    await _secureStorage.delete(key: AppConfig.userDataKey);
  }
}

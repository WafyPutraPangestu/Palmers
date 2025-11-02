import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/auth/data/models/user_model.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:palmers/core/config/app_config.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel userToCache);

  Future<UserModel> getLastUser();

  Future<void> cacheAccessToken(String token);

  Future<String?> getAccessToken();

  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;

  const AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> cacheAccessToken(String token) {
    return secureStorage.write(key: AppConfig.accessTokenKey, value: token);
  }

  @override
  Future<void> cacheUser(UserModel userToCache) {
    return secureStorage.write(
      key: AppConfig.userDataKey,
      value: jsonEncode(userToCache.toJson()),
    );
  }

  @override
  Future<void> clearCache() async {
    await secureStorage.delete(key: AppConfig.accessTokenKey);
    await secureStorage.delete(key: AppConfig.userDataKey);
  }

  @override
  Future<String?> getAccessToken() {
    return secureStorage.read(key: AppConfig.accessTokenKey);
  }

  @override
  Future<UserModel> getLastUser() async {
    final jsonString = await secureStorage.read(key: AppConfig.userDataKey);
    if (jsonString != null) {
      return UserModel.fromJson(jsonDecode(jsonString));
    } else {
      throw CacheFailure('No cached user found');
    }
  }
}

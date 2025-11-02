import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static const String appName = 'Palmers';
  static const String appVersion = '1.0.0';

  static String get baseUrl =>
      dotenv.env['BASE_URL'] ?? 'https://api.palmers.id';
  static String get apiVersion => dotenv.env['API_VERSION'] ?? 'v1';
  static String get fullApiUrl => '$baseUrl/api/$apiVersion';

  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  static const int cacheMaxAge = 300;

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  static final String loginEndpoint = "$fullApiUrl/auth/login";
  static final String registerEndpoint = "$fullApiUrl/auth/register";
  static final String logoutEndpoint = "$fullApiUrl/auth/logout";
  static final String refreshTokenEndpoint = "$fullApiUrl/auth/refresh";

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  static const int maxImageSizeInMB = 5;
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
}

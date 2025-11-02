import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:palmers/core/di/address_injection.dart';
import 'package:palmers/core/di/admin_order_injection.dart';
import 'package:palmers/core/di/admin_product_injection.dart';
import 'package:palmers/core/di/auth_injection.dart';
import 'package:palmers/core/di/cagegory_injection.dart';
import 'package:palmers/core/di/cart_injection.dart';
import 'package:palmers/core/di/checkout_injection.dart';
import 'package:palmers/core/di/order_injection.dart';
import 'package:palmers/core/di/payment_injection.dart';
import 'package:palmers/core/di/product_injection.dart';
import 'package:palmers/core/di/rating_injection.dart';
import 'package:palmers/core/di/theme_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

import '../network/api_client.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  await _setupCoreDependencies();

  await setupThemeDependencies();
  await setupAuthDependencies();
  await setupCategoryDependencies();
  await setupProductDependencies();
  await setupCartDependencies();
  await setupAddressDependencies();
  await setupCheckoutDependencies();
  await setupPaymentDependencies();
  await setupOrderDependencies();
  await setupAdminProductDependencies();
  await setupAdminOrderDependencies();
  await setupRatingDependencies();
}

Future<void> _setupCoreDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  getIt.registerLazySingleton<Dio>(() => Dio());
  getIt.registerLazySingleton<Logger>(() => Logger());

  getIt.registerLazySingleton<ApiClient>(() => ApiClient());
}

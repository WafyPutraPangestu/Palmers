// core/di/cart_injection.dart
import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:palmers/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:palmers/features/cart/domain/repositories/cart_repository.dart';
import 'package:palmers/features/cart/domain/usecases/get_cart_items_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/get_cart_summary_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/add_to_cart_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/update_cart_item_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/remove_from_cart_use_case.dart';
import 'package:palmers/features/cart/domain/usecases/clear_cart_use_case.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupCartDependencies() async {
  // Data Source
  getIt.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(remoteDataSource: getIt<CartRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerLazySingleton<GetCartItemsUseCase>(
    () => GetCartItemsUseCase(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<GetCartSummaryUseCase>(
    () => GetCartSummaryUseCase(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<AddToCartUseCase>(
    () => AddToCartUseCase(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<UpdateCartItemUseCase>(
    () => UpdateCartItemUseCase(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<RemoveFromCartUseCase>(
    () => RemoveFromCartUseCase(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<ClearCartUseCase>(
    () => ClearCartUseCase(getIt<CartRepository>()),
  );

  // Blocs
  getIt.registerFactory<CartItemsBloc>(
    () => CartItemsBloc(
      getCartItemsUseCase: getIt<GetCartItemsUseCase>(),
      addToCartUseCase: getIt<AddToCartUseCase>(),
      updateCartItemUseCase: getIt<UpdateCartItemUseCase>(),
      removeFromCartUseCase: getIt<RemoveFromCartUseCase>(),
      clearCartUseCase: getIt<ClearCartUseCase>(),
      cartSummaryBloc: getIt<CartSummaryBloc>(),
    ),
  );

  getIt.registerLazySingleton<CartSummaryBloc>(
    () =>
        CartSummaryBloc(getCartSummaryUseCase: getIt<GetCartSummaryUseCase>()),
  );
}

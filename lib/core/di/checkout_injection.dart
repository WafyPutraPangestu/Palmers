import 'package:get_it/get_it.dart';
import '../../features/checkout/data/datasources/checkout_remote_data_source.dart';
import '../../features/checkout/data/repositories/checkout_repository_impl.dart';
import '../../features/checkout/domain/repositories/checkout_repository.dart';
import '../../features/checkout/domain/usecases/calculate_shipping_use_case.dart';
import '../../features/checkout/domain/usecases/process_checkout_use_case.dart';
import '../../features/checkout/domain/usecases/get_checkout_summary_use_case.dart';
import '../../features/checkout/presentation/bloc/checkout_bloc.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

Future<void> setupCheckoutDependencies() async {
  // Data Source
  getIt.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(
      remoteDataSource: getIt<CheckoutRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<CalculateShippingUseCase>(
    () => CalculateShippingUseCase(getIt<CheckoutRepository>()),
  );

  getIt.registerLazySingleton<ProcessCheckoutUseCase>(
    () => ProcessCheckoutUseCase(getIt<CheckoutRepository>()),
  );

  getIt.registerLazySingleton<GetCheckoutSummaryUseCase>(
    () => GetCheckoutSummaryUseCase(getIt<CheckoutRepository>()),
  );

  // Bloc
  getIt.registerFactory<CheckoutBloc>(
    () => CheckoutBloc(
      calculateShippingUseCase: getIt<CalculateShippingUseCase>(),
      processCheckoutUseCase: getIt<ProcessCheckoutUseCase>(),
      getCheckoutSummaryUseCase: getIt<GetCheckoutSummaryUseCase>(),
      getAddressesUseCase: getIt(), // From address injection
      getCartItemsUseCase: getIt(), // From cart injection
    ),
  );
}

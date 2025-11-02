import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:palmers/features/orders/data/repositories/order_repository_impl.dart';
import 'package:palmers/features/orders/domain/repositories/order_repository.dart';
import 'package:palmers/features/orders/domain/usecases/get_orders_use_case.dart';
import 'package:palmers/features/orders/domain/usecases/get_order_detail_use_case.dart';
import 'package:palmers/features/orders/domain/usecases/resume_payment_use_case.dart';
import 'package:palmers/features/orders/domain/usecases/get_order_tracking_use_case.dart';
import 'package:palmers/features/orders/presentation/bloc/order_bloc.dart';
import 'package:palmers/features/orders/presentation/bloc/order_detail_bloc.dart';
import 'package:palmers/features/orders/presentation/bloc/order_tracking_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupOrderDependencies() async {
  // Data Source
  getIt.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: getIt<OrderRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerLazySingleton<GetOrdersUseCase>(
    () => GetOrdersUseCase(getIt<OrderRepository>()),
  );

  getIt.registerLazySingleton<GetOrderDetailUseCase>(
    () => GetOrderDetailUseCase(getIt<OrderRepository>()),
  );

  getIt.registerLazySingleton<ResumePaymentUseCase>(
    () => ResumePaymentUseCase(getIt<OrderRepository>()),
  );

  getIt.registerLazySingleton<GetOrderTrackingUseCase>(
    () => GetOrderTrackingUseCase(getIt<OrderRepository>()),
  );

  // Blocs
  getIt.registerLazySingleton<OrderBloc>(
    () => OrderBloc(getOrdersUseCase: getIt<GetOrdersUseCase>()),
  );

  getIt.registerFactory<OrderDetailBloc>(
    () => OrderDetailBloc(
      getOrderDetailUseCase: getIt<GetOrderDetailUseCase>(),
      resumePaymentUseCase: getIt<ResumePaymentUseCase>(),
    ),
  );

  getIt.registerFactory<OrderTrackingBloc>(
    () => OrderTrackingBloc(
      getOrderTrackingUseCase: getIt<GetOrderTrackingUseCase>(),
    ),
  );
}

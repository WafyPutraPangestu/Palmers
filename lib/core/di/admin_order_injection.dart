import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/admin/data/datasources/admin_order_remote_data_source.dart';
import 'package:palmers/features/admin/data/repositories/admin_order_repository_impl.dart';
import 'package:palmers/features/admin/domain/repositories/admin_order_repository.dart';
import 'package:palmers/features/admin/domain/usecases/order/export_orders_pdf_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/get_admin_order_by_id_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/get_admin_orders_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/order/update_order_status_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_statistics_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupAdminOrderDependencies() async {
  // Data Source
  getIt.registerLazySingleton<AdminOrderRemoteDataSource>(
    () => AdminOrderRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<AdminOrderRepository>(
    () => AdminOrderRepositoryImpl(
      remoteDataSource: getIt<AdminOrderRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<GetAdminOrdersUseCase>(
    () => GetAdminOrdersUseCase(getIt<AdminOrderRepository>()),
  );

  getIt.registerLazySingleton<GetAdminOrderByIdUseCase>(
    () => GetAdminOrderByIdUseCase(getIt<AdminOrderRepository>()),
  );

  getIt.registerLazySingleton<UpdateOrderStatusUseCase>(
    () => UpdateOrderStatusUseCase(getIt<AdminOrderRepository>()),
  );
  getIt.registerLazySingleton<ExportOrdersPdfUseCase>(
    () => ExportOrdersPdfUseCase(getIt<AdminOrderRepository>()),
  );

  // Blocs
  getIt.registerLazySingleton<AdminOrderBloc>(
    () => AdminOrderBloc(
      updateOrderStatusUseCase: getIt<UpdateOrderStatusUseCase>(),
      getAdminOrdersUseCase: getIt<GetAdminOrdersUseCase>(),
      exportOrdersPdfUseCase: getIt<ExportOrdersPdfUseCase>(),
    ),
  );

  getIt.registerLazySingleton<AdminOrderDetailBloc>(
    () => AdminOrderDetailBloc(
      getAdminOrderByIdUseCase: getIt<GetAdminOrderByIdUseCase>(),
      updateOrderStatusUseCase: getIt<UpdateOrderStatusUseCase>(),
    ),
  );
  getIt.registerLazySingleton<AdminOrderOptionsBloc>(
    () => AdminOrderOptionsBloc(
      adminOrderRepository: getIt<AdminOrderRepository>(),
    ),
  );
  getIt.registerLazySingleton<AdminOrderStatisticsBloc>(
    () => AdminOrderStatisticsBloc(
      adminOrderRepository: getIt<AdminOrderRepository>(),
    ),
  );
}

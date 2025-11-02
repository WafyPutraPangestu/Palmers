import 'package:get_it/get_it.dart';
import '../../features/payment/data/datasources/payment_remote_data_source.dart';
import '../../features/payment/data/repositories/payment_repository_impl.dart';
import '../../features/payment/domain/repositories/payment_repository.dart';
import '../../features/payment/domain/usecases/update_payment_status_use_case.dart';
import '../../features/payment/presentation/bloc/payment_bloc.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

Future<void> setupPaymentDependencies() async {
  // Data Source
  getIt.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(
      remoteDataSource: getIt<PaymentRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<UpdatePaymentStatusUseCase>(
    () => UpdatePaymentStatusUseCase(getIt<PaymentRepository>()),
  );

  // Bloc
  getIt.registerFactory<PaymentBloc>(
    () => PaymentBloc(
      updatePaymentStatusUseCase: getIt<UpdatePaymentStatusUseCase>(),
    ),
  );
}

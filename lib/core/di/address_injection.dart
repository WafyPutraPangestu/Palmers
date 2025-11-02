import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/address/data/datasources/address_remote_data_source.dart';
import 'package:palmers/features/address/data/repositories/address_repository_impl.dart';
import 'package:palmers/features/address/domain/repositories/address_repository.dart';
import 'package:palmers/features/address/domain/usecases/get_addresses_use_case.dart';
import 'package:palmers/features/address/domain/usecases/get_address_by_id_use_case.dart';
import 'package:palmers/features/address/domain/usecases/create_address_use_case.dart';
import 'package:palmers/features/address/domain/usecases/update_address_use_case.dart';
import 'package:palmers/features/address/domain/usecases/delete_address_use_case.dart';
import 'package:palmers/features/address/domain/usecases/set_default_address_use_case.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_action_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_detail_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupAddressDependencies() async {
  // Data Sources
  getIt.registerLazySingleton<AddressRemoteDataSource>(
    () => AddressRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repositories
  getIt.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(
      remoteDataSource: getIt<AddressRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton(
    () => GetAddressesUseCase(getIt<AddressRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetAddressByIdUseCase(getIt<AddressRepository>()),
  );
  getIt.registerLazySingleton(
    () => CreateAddressUseCase(getIt<AddressRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdateAddressUseCase(getIt<AddressRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeleteAddressUseCase(getIt<AddressRepository>()),
  );
  getIt.registerLazySingleton(
    () => SetDefaultAddressUseCase(getIt<AddressRepository>()),
  );

  // BLoCs - Terpisah untuk list dan actions
  getIt.registerFactory(
    () => AddressListBloc(getAddressesUseCase: getIt<GetAddressesUseCase>()),
  );

  getIt.registerFactory(
    () => AddressActionBloc(
      createAddressUseCase: getIt<CreateAddressUseCase>(),
      updateAddressUseCase: getIt<UpdateAddressUseCase>(),
      deleteAddressUseCase: getIt<DeleteAddressUseCase>(),
      setDefaultAddressUseCase: getIt<SetDefaultAddressUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => AddressDetailBloc(
      getAddressByIdUseCase: getIt<GetAddressByIdUseCase>(),
    ),
  );
}

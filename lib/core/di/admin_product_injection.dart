import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/admin/data/datasources/admin_product_remote_data_source.dart';
import 'package:palmers/features/admin/data/repositories/admin_product_repository_impl.dart';
import 'package:palmers/features/admin/domain/repositories/admin_product_repository.dart';
import 'package:palmers/features/admin/domain/usecases/product/create_product_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/delete_product_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/get_admin_product_by_id_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/get_admin_products_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/update_product_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_upsert_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupAdminProductDependencies() async {
  // Data Source
  getIt.registerLazySingleton<AdminProductRemoteDataSource>(
    () => AdminProductRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<AdminProductRepository>(
    () => AdminProductRepositoryImpl(
      remoteDataSource: getIt<AdminProductRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<GetAdminProductsUseCase>(
    () => GetAdminProductsUseCase(getIt<AdminProductRepository>()),
  );

  getIt.registerLazySingleton<GetAdminProductByIdUseCase>(
    () => GetAdminProductByIdUseCase(getIt<AdminProductRepository>()),
  );

  getIt.registerLazySingleton<CreateProductUseCase>(
    () => CreateProductUseCase(getIt<AdminProductRepository>()),
  );

  getIt.registerLazySingleton<UpdateProductUseCase>(
    () => UpdateProductUseCase(getIt<AdminProductRepository>()),
  );

  getIt.registerLazySingleton<DeleteProductUseCase>(
    () => DeleteProductUseCase(getIt<AdminProductRepository>()),
  );

  // Blocs
  getIt.registerLazySingleton<AdminProductBloc>(
    () => AdminProductBloc(
      getAdminProductsUseCase: getIt<GetAdminProductsUseCase>(),
      deleteProductUseCase: getIt<DeleteProductUseCase>(),
    ),
  );

  getIt.registerFactory<AdminProductDetailBloc>(
    () => AdminProductDetailBloc(
      getAdminProductByIdUseCase: getIt<GetAdminProductByIdUseCase>(),
    ),
  );

  getIt.registerFactory<AdminProductUpsertBloc>(
    () => AdminProductUpsertBloc(
      createProductUseCase: getIt<CreateProductUseCase>(),
      updateProductUseCase: getIt<UpdateProductUseCase>(),
    ),
  );
}

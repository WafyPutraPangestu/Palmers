import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/products/data/datasources/product_remote_data_source.dart';
import 'package:palmers/features/products/data/repositories/product_repository_impl.dart';
import 'package:palmers/features/products/domain/repositories/product_repository.dart';
import 'package:palmers/features/products/domain/usecases/get_products_use_case.dart';
import 'package:palmers/features/products/domain/usecases/get_featured_products_use_case.dart';
import 'package:palmers/features/products/domain/usecases/get_product_by_slug_use_case.dart';
import 'package:palmers/features/products/domain/usecases/get_related_products_use_case.dart';
import 'package:palmers/features/products/presentation/bloc/product_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/product_detail_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupProductDependencies() async {
  // Data Source
  getIt.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: getIt<ProductRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<GetProductsUseCase>(
    () => GetProductsUseCase(getIt<ProductRepository>()),
  );

  getIt.registerLazySingleton<GetFeaturedProductsUseCase>(
    () => GetFeaturedProductsUseCase(getIt<ProductRepository>()),
  );

  getIt.registerLazySingleton<GetProductBySlugUseCase>(
    () => GetProductBySlugUseCase(getIt<ProductRepository>()),
  );

  getIt.registerLazySingleton<GetRelatedProductsUseCase>(
    () => GetRelatedProductsUseCase(getIt<ProductRepository>()),
  );

  // Blocs
  getIt.registerLazySingleton<ProductBloc>(
    () => ProductBloc(getProductsUseCase: getIt<GetProductsUseCase>()),
  );

  getIt.registerLazySingleton<FeaturedProductsBloc>(
    () => FeaturedProductsBloc(
      getFeaturedProductsUseCase: getIt<GetFeaturedProductsUseCase>(),
    ),
  );

  getIt.registerFactory<ProductDetailBloc>(
    () => ProductDetailBloc(
      getProductBySlugUseCase: getIt<GetProductBySlugUseCase>(),
      getRelatedProductsUseCase: getIt<GetRelatedProductsUseCase>(),
    ),
  );
}

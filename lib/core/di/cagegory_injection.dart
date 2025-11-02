import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/admin/domain/usecases/category/create_category_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/category/delete_category_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/category/get_category_by_id_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/category/update_category_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_bloc.dart';
import 'package:palmers/features/category/data/datasources/category_remote_data_source.dart';
import 'package:palmers/features/category/data/repositories/category_repository_impl.dart';
import 'package:palmers/features/category/domain/repositories/category_repository.dart';
import 'package:palmers/features/category/domain/usecases/get_categories_use_case.dart';
import 'package:palmers/features/category/domain/usecases/get_featured_categories_use_case.dart';
import 'package:palmers/features/category/domain/usecases/get_category_by_slug_use_case.dart';
import 'package:palmers/features/category/presentation/bloc/category_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/featured_categories_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_detail_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupCategoryDependencies() async {
  // Data Source
  getIt.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      remoteDataSource: getIt<CategoryRemoteDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(getIt<CategoryRepository>()),
  );

  getIt.registerLazySingleton<GetFeaturedCategoriesUseCase>(
    () => GetFeaturedCategoriesUseCase(getIt<CategoryRepository>()),
  );

  getIt.registerLazySingleton<GetCategoryBySlugUseCase>(
    () => GetCategoryBySlugUseCase(getIt<CategoryRepository>()),
  );
  getIt.registerLazySingleton(
    () => CreateCategoryUseCase(getIt<CategoryRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdateCategoryUseCase(getIt<CategoryRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetCategoryByIdUseCase(getIt<CategoryRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeleteCategoryUseCase(getIt<CategoryRepository>()),
  );
  // Blocs
  getIt.registerLazySingleton<CategoryBloc>(
    () => CategoryBloc(
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
      deleteCategoryUseCase: getIt<DeleteCategoryUseCase>(),
    ),
  );

  getIt.registerLazySingleton<FeaturedCategoriesBloc>(
    () => FeaturedCategoriesBloc(
      getFeaturedCategoriesUseCase: getIt<GetFeaturedCategoriesUseCase>(),
    ),
  );

  getIt.registerFactory<CategoryDetailBloc>(
    () => CategoryDetailBloc(
      getCategoryBySlugUseCase: getIt<GetCategoryBySlugUseCase>(),
    ),
  );

  getIt.registerFactory<AdminCategoryDetailBloc>(
    () => AdminCategoryDetailBloc(
      getCategoryByIdUseCase: getIt<GetCategoryByIdUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => CategoryUpsertBloc(
      createCategoryUseCase: getIt<CreateCategoryUseCase>(),
      updateCategoryUseCase: getIt<UpdateCategoryUseCase>(),
    ),
  );
}

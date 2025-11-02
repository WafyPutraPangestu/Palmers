import 'package:get_it/get_it.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/rating/data/datasources/rating_remote_data_source.dart';
import 'package:palmers/features/rating/data/repositories/rating_repository_impl.dart';
import 'package:palmers/features/rating/domain/repositories/rating_repository.dart';
import 'package:palmers/features/rating/domain/usecases/get_user_ratings_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/get_product_ratings_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/get_rating_by_id_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/get_user_rating_for_product_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/create_rating_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/update_rating_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/delete_rating_use_case.dart';
import 'package:palmers/features/rating/domain/usecases/check_rating_eligibility_use_case.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/product_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupRatingDependencies() async {
  // Data Source
  getIt.registerLazySingleton<RatingRemoteDataSource>(
    () => RatingRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Repository
  getIt.registerLazySingleton<RatingRepository>(
    () =>
        RatingRepositoryImpl(remoteDataSource: getIt<RatingRemoteDataSource>()),
  );

  // Use Cases
  getIt.registerLazySingleton(
    () => GetUserRatingsUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetProductRatingsUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetRatingByIdUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetUserRatingForProductUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => CreateRatingUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdateRatingUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeleteRatingUseCase(getIt<RatingRepository>()),
  );
  getIt.registerLazySingleton(
    () => CheckRatingEligibilityUseCase(getIt<RatingRepository>()),
  );

  // Blocs
  getIt.registerFactory(
    () =>
        UserRatingsBloc(getUserRatingsUseCase: getIt<GetUserRatingsUseCase>()),
  );

  getIt.registerFactory(
    () => ProductRatingsBloc(
      getProductRatingsUseCase: getIt<GetProductRatingsUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => RatingDetailBloc(
      getRatingByIdUseCase: getIt<GetRatingByIdUseCase>(),
      getUserRatingForProductUseCase: getIt<GetUserRatingForProductUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => RatingActionsBloc(
      createRatingUseCase: getIt<CreateRatingUseCase>(),
      updateRatingUseCase: getIt<UpdateRatingUseCase>(),
      deleteRatingUseCase: getIt<DeleteRatingUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => RatingEligibilityBloc(
      checkRatingEligibilityUseCase: getIt<CheckRatingEligibilityUseCase>(),
    ),
  );
}

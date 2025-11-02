import 'package:get_it/get_it.dart';
import 'package:palmers/features/theme/data/datasources/theme_local_data_source.dart';
import 'package:palmers/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:palmers/features/theme/domain/repositories/theme_repository.dart';
import 'package:palmers/features/theme/domain/usecases/get_theme_use_case.dart';
import 'package:palmers/features/theme/domain/usecases/save_theme_use_case.dart';
import 'package:palmers/features/theme/presentation/bloc/theme_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupThemeDependencies() async {
  getIt.registerLazySingleton<ThemeLocalDataSource>(
    () => ThemeLocalDataSourceImpl(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<ThemeRepository>(
    () => ThemeRepositoryImpl(getIt<ThemeLocalDataSource>()),
  );

  getIt.registerLazySingleton(() => GetThemeUseCase(getIt<ThemeRepository>()));
  getIt.registerLazySingleton(() => SaveThemeUseCase(getIt<ThemeRepository>()));

  getIt.registerLazySingleton(
    () => ThemeBloc(
      getThemeUseCase: getIt<GetThemeUseCase>(),
      saveThemeUseCase: getIt<SaveThemeUseCase>(),
    ),
  );
}

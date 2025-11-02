import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:palmers/core/network/api_client.dart';
import 'package:palmers/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:palmers/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:palmers/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:palmers/features/auth/domain/repositories/auth_repository.dart';
import 'package:palmers/features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/logout_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/verify_email_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/resend_verification_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/get_current_user_use_case.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupAuthDependencies() async {
  // Data Sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(secureStorage: getIt<FlutterSecureStorage>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ForgotPasswordUseCase>(
    () => ForgotPasswordUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<VerifyEmailUseCase>(
    () => VerifyEmailUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ResendVerificationUseCase>(
    () => ResendVerificationUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(getIt<AuthRepository>()),
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
      forgotPasswordUseCase: getIt<ForgotPasswordUseCase>(),
      resetPasswordUseCase: getIt<ResetPasswordUseCase>(),
      verifyEmailUseCase: getIt<VerifyEmailUseCase>(),
      resendVerificationUseCase: getIt<ResendVerificationUseCase>(),
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
    ),
  );
}

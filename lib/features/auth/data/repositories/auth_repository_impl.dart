import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/app_error.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:palmers/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';
import 'package:palmers/features/auth/domain/repositories/auth_repository.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> login(LoginParams params) async {
    try {
      final userModel = await remoteDataSource.login(params);
      if (userModel.token != null) {
        await localDataSource.cacheAccessToken(userModel.token!);
      }

      await localDataSource.cacheUser(userModel);
      final userEntity = userModel.toEntity();

      return Right(userEntity);
    } on ValidationError catch (e) {
      AppLogger.error(
        'Login validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Login error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Login unexpected error: $e');
      return Left(ServerFailure('Gagal login. Silakan coba lagi.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(RegisterParams params) async {
    try {
      final userModel = await remoteDataSource.register(params);
      return Right(userModel.toEntity());
    } on ValidationError catch (e) {
      AppLogger.error(
        'Register validation error: ${e.message}, errors: ${e.errors}',
      );
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AppError catch (e) {
      AppLogger.error('Register error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Register unexpected error: $e');
      return Left(ServerFailure('Gagal mendaftar. Silakan coba lagi.'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();

      await localDataSource.clearCache();

      return const Right(null);
    } on AppError catch (e) {
      AppLogger.error('Logout error: ${e.message}');

      await localDataSource.clearCache();
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Logout unexpected error: $e');

      await localDataSource.clearCache();
      return Left(
        ServerFailure(
          'Gagal logout dari server, tapi data lokal sudah dihapus',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> checkAuthStatus() async {
    try {
      final token = await localDataSource.getAccessToken();

      if (token != null) {
        final user = await localDataSource.getLastUser();

        return Right(user.toEntity());
      }

      return const Right(null);
    } catch (e) {
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();
      await localDataSource.cacheUser(userModel);
      return Right(userModel.toEntity());
    } on AppError catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Gagal mengambil data user terbaru'));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword(
    ForgotPasswordParams params,
  ) async {
    try {
      await remoteDataSource.forgotPassword(params);
      return const Right(null);
    } on AppError catch (e) {
      AppLogger.error('Forgot password error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Forgot password unexpected error: $e');
      return Left(ServerFailure('Gagal mengirim link reset password'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(
    ResetPasswordParams params,
  ) async {
    try {
      await remoteDataSource.resetPassword(params);
      return const Right(null);
    } on AppError catch (e) {
      AppLogger.error('Reset password error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Reset password unexpected error: $e');
      return Left(ServerFailure('Gagal reset password'));
    }
  }

  @override
  Future<Either<Failure, void>> verifyEmail() async {
    try {
      await remoteDataSource.verifyEmail();
      return const Right(null);
    } on AppError catch (e) {
      AppLogger.error('Verify email error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Verify email unexpected error: $e');
      return Left(ServerFailure('Gagal verifikasi email'));
    }
  }

  @override
  Future<Either<Failure, void>> resendVerification() async {
    try {
      await remoteDataSource.resendVerification();
      return const Right(null);
    } on AppError catch (e) {
      AppLogger.error('Resend verification error: ${e.message}');
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.error('Resend verification unexpected error: $e');
      return Left(ServerFailure('Gagal kirim ulang verifikasi email'));
    }
  }
}

import 'package:dartz/dartz.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(LoginParams params);
  Future<Either<Failure, UserEntity>> register(RegisterParams params);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, UserEntity?>> checkAuthStatus();
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, void>> forgotPassword(ForgotPasswordParams params);
  Future<Either<Failure, void>> resetPassword(ResetPasswordParams params);
  Future<Either<Failure, void>> verifyEmail();
  Future<Either<Failure, void>> resendVerification();
}

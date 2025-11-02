import 'package:equatable/equatable.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class LoginEvent extends AuthEvent {
  final LoginParams params;
  const LoginEvent(this.params);

  @override
  List<Object?> get props => [params];
}

class RegisterEvent extends AuthEvent {
  final RegisterParams params;
  const RegisterEvent(this.params);

  @override
  List<Object?> get props => [params];
}

class LogoutEvent extends AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}

class ForgotPasswordEvent extends AuthEvent {
  final ForgotPasswordParams params;
  const ForgotPasswordEvent(this.params);

  @override
  List<Object?> get props => [params];
}

class ResetPasswordEvent extends AuthEvent {
  final ResetPasswordParams params;
  const ResetPasswordEvent(this.params);

  @override
  List<Object?> get props => [params];
}

class VerifyEmailEvent extends AuthEvent {}

class ResendVerificationEvent extends AuthEvent {}

class GetCurrentUserEvent extends AuthEvent {}

class ClearAuthErrorEvent extends AuthEvent {}

import 'package:equatable/equatable.dart';
import 'package:palmers/features/auth/domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {
  final AuthStateType type;

  const AuthLoadingState({this.type = AuthStateType.checkAuth});

  @override
  List<Object?> get props => [type];
}

class AuthenticatedState extends AuthState {
  final UserEntity user;
  final bool isRefreshingUser;
  final String? refreshUserError;

  const AuthenticatedState(
    this.user, {
    this.isRefreshingUser = false,
    this.refreshUserError,
  });

  AuthenticatedState copyWith({
    UserEntity? user,
    bool? isRefreshingUser,
    String? refreshUserError,
  }) {
    return AuthenticatedState(
      user ?? this.user,
      isRefreshingUser: isRefreshingUser ?? this.isRefreshingUser,
      refreshUserError: refreshUserError,
    );
  }

  @override
  List<Object?> get props => [user, isRefreshingUser, refreshUserError];
}

class UnauthenticatedState extends AuthState {}

class AuthErrorState extends AuthState {
  final String message;
  final AuthStateType type;

  const AuthErrorState(this.message, {this.type = AuthStateType.checkAuth});

  @override
  List<Object?> get props => [message, type];
}

class RegistrationSuccessState extends AuthState {
  final String message;
  final UserEntity user;

  const RegistrationSuccessState({required this.message, required this.user});

  @override
  List<Object?> get props => [message, user];
}

class ForgotPasswordSuccessState extends AuthState {
  final String message;

  const ForgotPasswordSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

class ResetPasswordSuccessState extends AuthState {
  final String message;

  const ResetPasswordSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

class EmailVerificationSuccessState extends AuthState {
  final String message;

  const EmailVerificationSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

class ResendVerificationSuccessState extends AuthState {
  final String message;

  const ResendVerificationSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}

enum AuthStateType {
  checkAuth,
  login,
  register,
  logout,
  forgotPassword,
  resetPassword,
  verifyEmail,
  resendVerification,
}

class AuthValidationErrorState extends AuthState {
  final String message;
  final Map<String, List<String>>? errors;
  final AuthStateType type;

  const AuthValidationErrorState(
    this.message, {
    this.errors,
    this.type = AuthStateType.checkAuth,
  });

  String? getFieldError(String fieldName) {
    if (errors == null) return null;
    final fieldErrors = errors![fieldName];
    return fieldErrors != null && fieldErrors.isNotEmpty
        ? fieldErrors.first
        : null;
  }

  String getAllErrorsAsString() {
    if (errors == null || errors!.isEmpty) return message;

    final List<String> allErrors = [];

    errors!.forEach((field, fieldErrors) {
      for (String error in fieldErrors) {
        allErrors.add('• $error');
      }
    });

    return allErrors.join('\n');
  }

  bool hasFieldError(String fieldName) {
    return errors != null &&
        errors!.containsKey(fieldName) &&
        errors![fieldName]!.isNotEmpty;
  }

  @override
  List<Object?> get props => [message, errors, type];
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/usecase/usecase.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/logout_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/resend_verification_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/verify_email_use_case.dart';
import 'package:palmers/features/auth/domain/usecases/get_current_user_use_case.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckAuthStatusUseCase checkAuthStatusUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final VerifyEmailUseCase verifyEmailUseCase;
  final ResendVerificationUseCase resendVerificationUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.checkAuthStatusUseCase,
    required this.forgotPasswordUseCase,
    required this.resetPasswordUseCase,
    required this.verifyEmailUseCase,
    required this.resendVerificationUseCase,
    required this.getCurrentUserUseCase,
  }) : super(AuthInitialState()) {
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<ResetPasswordEvent>(_onResetPassword);
    on<VerifyEmailEvent>(_onVerifyEmail);
    on<ResendVerificationEvent>(_onResendVerification);
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<ClearAuthErrorEvent>(_onClearAuthError);
  }

  @override
  void onChange(Change<AuthState> change) {
    super.onChange(change);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState(type: AuthStateType.login));

    final result = await loginUseCase(event.params);

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            AuthValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: AuthStateType.login,
            ),
          );
        } else {
          emit(AuthErrorState(failure.message, type: AuthStateType.login));
        }
      },
      (user) {
        emit(AuthenticatedState(user));
      },
    );
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState(type: AuthStateType.register));

    final result = await registerUseCase(event.params);

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            AuthValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: AuthStateType.register,
            ),
          );
        } else {
          emit(AuthErrorState(failure.message, type: AuthStateType.register));
        }
      },
      (user) => emit(
        RegistrationSuccessState(
          message: 'Registrasi berhasil! Silakan cek email untuk verifikasi.',
          user: user,
        ),
      ),
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState(type: AuthStateType.logout));

    final result = await logoutUseCase(NoParams());

    result.fold((failure) {}, (_) {
      emit(UnauthenticatedState());
    });
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState(type: AuthStateType.checkAuth));

    final result = await checkAuthStatusUseCase(NoParams());

    result.fold(
      (failure) {
        emit(UnauthenticatedState());
      },
      (user) {
        if (user != null) {
          emit(AuthenticatedState(user));
        } else {
          emit(UnauthenticatedState());
        }
      },
    );
  }

  Future<void> _onForgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState(type: AuthStateType.forgotPassword));

    final result = await forgotPasswordUseCase(event.params);

    result.fold(
      (failure) => emit(
        AuthErrorState(failure.message, type: AuthStateType.forgotPassword),
      ),
      (_) => emit(
        ForgotPasswordSuccessState(
          'Link reset password telah dikirim ke email Anda.',
        ),
      ),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState(type: AuthStateType.resetPassword));

    final result = await resetPasswordUseCase(event.params);

    result.fold(
      (failure) => emit(
        AuthErrorState(failure.message, type: AuthStateType.resetPassword),
      ),
      (_) => emit(
        ResetPasswordSuccessState(
          'Password berhasil direset. Silakan login dengan password baru.',
        ),
      ),
    );
  }

  Future<void> _onVerifyEmail(
    VerifyEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState(type: AuthStateType.verifyEmail));

    final result = await verifyEmailUseCase(NoParams());

    result.fold(
      (failure) => emit(
        AuthErrorState(failure.message, type: AuthStateType.verifyEmail),
      ),
      (_) =>
          emit(EmailVerificationSuccessState('Email berhasil diverifikasi!')),
    );
  }

  Future<void> _onResendVerification(
    ResendVerificationEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState(type: AuthStateType.resendVerification));

    final result = await resendVerificationUseCase(NoParams());

    result.fold(
      (failure) => emit(
        AuthErrorState(failure.message, type: AuthStateType.resendVerification),
      ),
      (_) => emit(
        ResendVerificationSuccessState(
          'Link verifikasi telah dikirim ulang ke email Anda.',
        ),
      ),
    );
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthenticatedState) {
      final currentState = state as AuthenticatedState;
      emit(currentState.copyWith(isRefreshingUser: true));

      final result = await getCurrentUserUseCase(NoParams());

      result.fold(
        (failure) => emit(
          currentState.copyWith(
            isRefreshingUser: false,
            refreshUserError: failure.message,
          ),
        ),
        (user) => emit(AuthenticatedState(user)),
      );
    }
  }

  Future<void> _onClearAuthError(
    ClearAuthErrorEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthErrorState) {
      emit(AuthInitialState());
    } else if (state is AuthenticatedState) {
      final currentState = state as AuthenticatedState;
      emit(currentState.copyWith(refreshUserError: null));
    }
  }
}

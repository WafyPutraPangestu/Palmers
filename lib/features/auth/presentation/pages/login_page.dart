import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/widgets/app_input_fields.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import 'package:palmers/core/widgets/validation_error_widget.dart';
import 'package:palmers/features/auth/domain/usecases/login_use_case.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_event.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _rememberMe = false;
  Map<String, List<String>>? _validationErrors;
  String? _generalErrorMessage;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );

    _animationController.forward();

    // _emailController.text = 'admin@gmail.com';
    _emailController.text = 'purppleblue38@gmail.com';
    _passwordController.text = 'password';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    setState(() {
      _validationErrors = null;
      _generalErrorMessage = null;
    });

    context.hideKeyboard();

    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        LoginEvent(
          LoginParams(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        ),
      );
    }
  }

  void _handleValidationError(AuthValidationErrorState state) {
    setState(() {
      _validationErrors = state.errors;
    });
  }

  void _handleGeneralError(String message) {
    setState(() {
      _generalErrorMessage = message;
    });

    _animationController.reset();
    _animationController.forward();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthenticatedState) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.goToHomeAfterLogin();
            });
          } else if (state is AuthValidationErrorState &&
              state.type == AuthStateType.login) {
            _handleValidationError(state);
          } else if (state is AuthErrorState &&
              state.type == AuthStateType.login) {
            _handleGeneralError(state.message);
          }
        },
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: context.defaultPadding,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: context.height * 0.08),

                      _buildHeader(),
                      context.extraLargeSpacing,

                      if ((_validationErrors != null &&
                              _validationErrors!.isNotEmpty) ||
                          _generalErrorMessage != null)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          child: ValidationErrorWidget(
                            errors: _validationErrors ?? const {},
                            generalMessage: _generalErrorMessage,
                          ),
                        ),

                      _buildEmailField(),
                      context.defaultSpacing,

                      _buildPasswordField(),
                      context.smallSpacing,

                      _buildRememberMeAndForgot(),
                      context.extraLargeSpacing,

                      _buildLoginButton(),
                      context.largeSpacing,

                      _buildRegisterLink(),

                      // context.largeSpacing,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Container(
        //   width: 80,
        //   height: 80,
        //   decoration: BoxDecoration(
        //     gradient: LinearGradient(
        //       begin: Alignment.topLeft,
        //       end: Alignment.bottomRight,
        //       colors: [
        //         context.colorScheme.primary,
        //         context.colorScheme.secondary,
        //       ],
        //     ),
        //     borderRadius: context.largeBorderRadius,
        //     boxShadow: [
        //       BoxShadow(
        //         color: context.colorScheme.primary.withOpacity(0.3),
        //         blurRadius: 20,
        //         offset: const Offset(0, 10),
        //       ),
        //     ],
        //   ),
        //   child: Icon(
        //     Icons.shopping_bag_outlined,
        //     size: 40,
        //     color: context.colorScheme.onPrimary,
        //   ),
        // ),
        Image.asset('assets/images/logo/logo.png', width: 80, height: 80),
        context.largeSpacing,

        Text(
          'Selamat Datang',
          style: AppTextStyles.headlineMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        context.smallSpacing,

        Text(
          'Masuk ke akun Anda untuk melanjutkan berbelanja di Reoncy',
          style: AppTextStyles.bodyLarge.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return AppInputField(
      controller: _emailController,
      focusNode: _emailFocus,
      label: 'Email',
      hint: 'Masukkan email Anda',
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      prefixIcon: Icon(
        Icons.email_outlined,
        color: context.colorScheme.primary,
      ),
      validator: _validateEmail,
      errorText: _validationErrors?['email']?.first,
      onSubmitted: (_) => context.requestFocus(_passwordFocus),
    );
  }

  Widget _buildPasswordField() {
    return AppInputField(
      controller: _passwordController,
      focusNode: _passwordFocus,
      label: 'Password',
      hint: 'Masukkan password Anda',
      obscureText: true,
      textInputAction: TextInputAction.done,
      prefixIcon: Icon(Icons.lock_outlined, color: context.colorScheme.primary),
      validator: _validatePassword,
      errorText: _validationErrors?['password']?.first,
      onSubmitted: (_) => _handleLogin(),
    );
  }

  Widget _buildRememberMeAndForgot() {
    return Row(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: _rememberMe,
              onChanged: (value) {
                setState(() {
                  _rememberMe = value ?? false;
                });
              },
              activeColor: context.colorScheme.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _rememberMe = !_rememberMe;
                });
              },
              child: Text(
                'Ingat saya',
                style: AppTextStyles.bodySmall.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),

        // const Spacer(),

        // AppTextButton(
        //   text: 'Lupa Password?',
        //   onPressed: () => context.goToForgotPassword(),
        //   foregroundColor: context.colorScheme.primary,
        // ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading =
            state is AuthLoadingState && state.type == AuthStateType.login;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: context.defaultBorderRadius,
            boxShadow: !isLoading
                ? [
                    BoxShadow(
                      color: context.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: AppButton(
            text: 'Masuk',
            onPressed: isLoading ? null : _handleLogin,
            isLoading: isLoading,
            size: const Size.fromHeight(AppSpacing.huge + 4),
            icon: !isLoading
                ? Icon(
                    Icons.login,
                    color: context.colorScheme.onPrimary,
                    size: 20,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Belum punya akun? ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        AppTextButton(
          text: 'Daftar Sekarang',
          onPressed: () => context.goToRegisterAndClearHistory(),
          foregroundColor: context.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: context.colorScheme.outlineVariant,
          ),
        ),
        Padding(
          padding: context.horizontalPadding,
          child: Text(
            'ATAU',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: context.colorScheme.outlineVariant,
          ),
        ),
      ],
    );
  }
}

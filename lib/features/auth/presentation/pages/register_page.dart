import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/widgets/app_input_fields.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import 'package:palmers/core/widgets/validation_error_widget.dart';
import 'package:palmers/features/auth/domain/usecases/register_use_case.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_event.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _acceptTerms = false;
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

    _nameController.text = 'Edo';
    _emailController.text = 'test@gmail.com';
    _passwordController.text = 'password';
    _confirmPasswordController.text = 'password';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    setState(() {
      _validationErrors = null;
      _generalErrorMessage = null;
    });

    context.hideKeyboard();

    if (_formKey.currentState?.validate() ?? false) {
      if (!_acceptTerms) {
        context.showErrorSnackBar('Anda harus menyetujui syarat dan ketentuan');
        return;
      }

      context.read<AuthBloc>().add(
        RegisterEvent(
          RegisterParams(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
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

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    if (value.trim().length < 2) {
      return 'Nama minimal 2 karakter';
    }
    return null;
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

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != _passwordController.text) {
      return 'Konfirmasi password tidak cocok';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,

      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is RegistrationSuccessState) {
            context.showSuccessSnackBar(state.message);
            context.goToLoginAndClearHistory();
          } else if (state is AuthValidationErrorState &&
              state.type == AuthStateType.register) {
            _handleValidationError(state);
          } else if (state is AuthErrorState &&
              state.type == AuthStateType.register) {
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
                      SizedBox(height: context.height * 0.05),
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

                      _buildNameField(),
                      context.defaultSpacing,
                      _buildEmailField(),
                      context.defaultSpacing,
                      _buildPasswordField(),
                      context.defaultSpacing,
                      _buildConfirmPasswordField(),
                      context.largeSpacing,
                      _buildTermsCheckbox(),
                      context.extraLargeSpacing,
                      _buildRegisterButton(),
                      context.largeSpacing,
                      _buildLoginLink(),
                      context.largeSpacing,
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
        //     Icons.person_add_alt_1_outlined,
        //     size: 40,
        //     color: context.colorScheme.onPrimary,
        //   ),
        // ),
        Image.asset('assets/images/logo/logo.png', width: 80, height: 80),

        context.largeSpacing,
        Text(
          'Buat Akun Baru',
          style: AppTextStyles.headlineMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        context.smallSpacing,
        Text(
          'Daftar untuk memulai pengalaman berbelanja terbaik',
          style: AppTextStyles.bodyLarge.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return AppInputField(
      controller: _nameController,
      focusNode: _nameFocus,
      label: 'Nama Lengkap',
      hint: 'Masukkan nama lengkap Anda',
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.next,
      prefixIcon: Icon(
        Icons.person_outlined,
        color: context.colorScheme.primary,
      ),
      validator: _validateName,
      errorText: _validationErrors?['name']?.first,
      onSubmitted: (_) => context.requestFocus(_emailFocus),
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
      textInputAction: TextInputAction.next,
      prefixIcon: Icon(Icons.lock_outline, color: context.colorScheme.primary),
      validator: _validatePassword,
      errorText: _validationErrors?['password']?.first,
      onSubmitted: (_) => context.requestFocus(_confirmPasswordFocus),
    );
  }

  Widget _buildConfirmPasswordField() {
    return AppInputField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocus,
      label: 'Konfirmasi Password',
      hint: 'Ulangi password Anda',
      obscureText: true,
      textInputAction: TextInputAction.done,
      prefixIcon: Icon(Icons.lock_outline, color: context.colorScheme.primary),
      validator: _validateConfirmPassword,
      errorText: _validationErrors?['password_confirmation']?.first,
      onSubmitted: (_) => _handleRegister(),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: _acceptTerms,
          onChanged: (value) {
            setState(() {
              _acceptTerms = value ?? false;
            });
          },
          activeColor: context.colorScheme.primary,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _acceptTerms = !_acceptTerms;
              });
            },
            child: Text.rich(
              TextSpan(
                text: 'Saya setuju dengan ',
                style: AppTextStyles.bodySmall,
                children: [
                  TextSpan(
                    text: 'Syarat dan Ketentuan',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading =
            state is AuthLoadingState && state.type == AuthStateType.register;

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
            text: 'Daftar',
            onPressed: isLoading ? null : _handleRegister,
            isLoading: isLoading,
            size: const Size.fromHeight(AppSpacing.huge + 4),
            icon: !isLoading
                ? Icon(
                    Icons.arrow_forward,
                    color: context.colorScheme.onPrimary,
                    size: 20,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        AppTextButton(
          text: 'Masuk',
          onPressed: () => context.goToLogin(),
          foregroundColor: context.colorScheme.primary,
        ),
      ],
    );
  }
}

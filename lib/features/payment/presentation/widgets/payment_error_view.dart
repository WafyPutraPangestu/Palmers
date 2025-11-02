// lib/features/payment/presentation/widgets/payment_error_view.dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';

class PaymentErrorView extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onOpenInBrowser;
  final VoidCallback onGoBack;

  const PaymentErrorView({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    required this.onOpenInBrowser,
    required this.onGoBack,
  });

  @override
  State<PaymentErrorView> createState() => _PaymentErrorViewState();
}

class _PaymentErrorViewState extends State<PaymentErrorView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Center(
          child: SingleChildScrollView(
            padding: context.defaultPadding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildErrorIcon(),
                context.extraLargeSpacing,
                _buildTitle(),
                context.defaultSpacing,
                _buildMessage(),
                context.extraLargeSpacing,
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorIcon() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colorScheme.errorContainer,
              context.colorScheme.errorContainer.withOpacity(0.8),
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.error.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          Icons.error_outline_rounded,
          size: 60,
          color: context.colorScheme.error,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.title,
      style: AppTextStyles.headlineSmall.copyWith(
        fontWeight: FontWeight.bold,
        color: context.colorScheme.error,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage() {
    return Text(
      widget.message,
      style: AppTextStyles.bodyLarge.copyWith(
        color: context.colorScheme.onSurfaceVariant,
        height: 1.5,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Retry button
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: context.defaultBorderRadius,
            boxShadow: [
              BoxShadow(
                color: context.colorScheme.primary.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AppButton(
            text: 'Coba Lagi',
            onPressed: widget.onRetry,
            icon: Icon(
              Icons.refresh_rounded,
              color: context.colorScheme.onPrimary,
              size: 20,
            ),
            size: const Size.fromHeight(AppSpacing.huge + 4),
          ),
        ),

        context.defaultSpacing,

        // Open in browser button
        SizedBox(
          width: double.infinity,
          child: AppOutlinedButton(
            text: 'Buka di Browser',
            onPressed: widget.onOpenInBrowser,
            icon: Icon(
              Icons.open_in_browser_rounded,
              color: context.colorScheme.primary,
              size: 20,
            ),
            size: const Size.fromHeight(AppSpacing.huge + 4),
          ),
        ),

        context.defaultSpacing,

        // Back button
        SizedBox(
          width: double.infinity,
          child: AppTextButton(
            text: 'Kembali',
            onPressed: widget.onGoBack,
            foregroundColor: context.colorScheme.onSurfaceVariant,
            size: const Size.fromHeight(AppSpacing.huge),
          ),
        ),
      ],
    );
  }
}

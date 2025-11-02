// lib/features/payment/presentation/widgets/payment_status_dialog.dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';

class PaymentStatusDialog extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final String primaryAction;
  final VoidCallback onPrimaryAction;
  final String? secondaryAction;
  final VoidCallback? onSecondaryAction;
  final bool showSecondaryAction;

  const PaymentStatusDialog({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.primaryAction,
    required this.onPrimaryAction,
    this.secondaryAction,
    this.onSecondaryAction,
    this.showSecondaryAction = true,
  });

  @override
  State<PaymentStatusDialog> createState() => _PaymentStatusDialogState();
}

class _PaymentStatusDialogState extends State<PaymentStatusDialog>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _scaleController.forward();
    _fadeController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: context.largeBorderRadius),
      backgroundColor: context.colorScheme.surface,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl + AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusIcon(),
              context.largeSpacing,
              _buildTitle(),
              context.defaultSpacing,
              _buildMessage(),
              context.extraLargeSpacing,
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.iconColor.withOpacity(0.15),
                    widget.iconColor.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.iconColor.withOpacity(0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.iconColor.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(widget.icon, size: 48, color: widget.iconColor),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.title,
      style: AppTextStyles.headlineMedium.copyWith(
        fontWeight: FontWeight.bold,
        color: widget.iconColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage() {
    return Text(
      widget.message,
      style: AppTextStyles.bodyLarge.copyWith(
        color: context.colorScheme.onSurfaceVariant,
        height: 1.4,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Primary Action Button
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: context.defaultBorderRadius,
            boxShadow: [
              BoxShadow(
                color: widget.iconColor.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AppButton(
            text: widget.primaryAction,
            onPressed: widget.onPrimaryAction,
            backgroundColor: widget.iconColor,
            foregroundColor: _getTextColorForBackground(widget.iconColor),
            size: const Size.fromHeight(AppSpacing.huge + 4),
          ),
        ),

        // Secondary Action Button
        if (widget.showSecondaryAction && widget.secondaryAction != null) ...[
          context.defaultSpacing,
          SizedBox(
            width: double.infinity,
            child: AppTextButton(
              text: widget.secondaryAction!,
              onPressed: widget.onSecondaryAction,
              foregroundColor: context.colorScheme.onSurfaceVariant,
              size: const Size.fromHeight(AppSpacing.huge),
            ),
          ),
        ],
      ],
    );
  }

  Color _getTextColorForBackground(Color backgroundColor) {
    // Simple luminance calculation to determine if text should be light or dark
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }
}

// Enhanced PaymentLoadingIndicator with consistent styling
class PaymentLoadingIndicator extends StatefulWidget {
  final String message;
  final String? subMessage;

  const PaymentLoadingIndicator({
    super.key,
    required this.message,
    this.subMessage,
  });

  @override
  State<PaymentLoadingIndicator> createState() =>
      _PaymentLoadingIndicatorState();
}

class _PaymentLoadingIndicatorState extends State<PaymentLoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late AnimationController _dotsController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _dotsController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
    _fadeController.forward();
    _dotsController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        color: context.colorScheme.surface.withOpacity(0.95),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAnimatedLoadingIcon(),
              context.extraLargeSpacing,
              _buildLoadingText(),
              if (widget.subMessage != null) ...[
                context.smallSpacing,
                _buildSubText(),
              ],
              context.largeSpacing,
              _buildLoadingDots(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLoadingIcon() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colorScheme.primary,
                  context.colorScheme.secondary,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.primary.withOpacity(0.4),
                  blurRadius: 25,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingText() {
    return Text(
      widget.message,
      style: AppTextStyles.titleLarge.copyWith(
        fontWeight: FontWeight.bold,
        color: context.colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubText() {
    return Text(
      widget.subMessage!,
      style: AppTextStyles.bodyLarge.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _dotsController,
          builder: (context, child) {
            final delay = index * 0.2;
            final animValue = (_dotsController.value + delay) % 1.0;
            final opacity = (1.0 - (animValue - 0.5).abs() * 2).clamp(0.3, 1.0);
            final scale = 0.8 + (0.4 * opacity);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary.withOpacity(opacity),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

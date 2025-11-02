import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

class AppScrollToTopButton extends StatelessWidget {
  final ScrollController scrollController;
  final String? label;
  final IconData? icon;
  final bool Function()? shouldShow;

  const AppScrollToTopButton({
    super.key,
    required this.scrollController,
    this.label,
    this.icon,
    this.shouldShow,
  });

  @override
  Widget build(BuildContext context) {
    if (shouldShow?.call() != true) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      onPressed: () {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
      icon: Icon(icon ?? Icons.keyboard_arrow_up),
      label: Text(label ?? 'Ke Atas'),
      backgroundColor: context.colorScheme.primary,
      foregroundColor: context.colorScheme.onPrimary,
    );
  }
}

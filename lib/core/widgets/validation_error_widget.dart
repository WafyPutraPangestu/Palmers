import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';

class ValidationErrorWidget extends StatelessWidget {
  final Map<String, List<String>> errors;
  final String? generalMessage;

  const ValidationErrorWidget({
    super.key,
    required this.errors,
    this.generalMessage,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasGeneralMessage =
        generalMessage != null && generalMessage!.isNotEmpty;

    if (errors.isEmpty && !hasGeneralMessage) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.errorContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: context.colorScheme.error.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasGeneralMessage) ...[
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: context.colorScheme.error,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    generalMessage!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          ...errors.entries.expand(
            (entry) => entry.value.map(
              (error) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

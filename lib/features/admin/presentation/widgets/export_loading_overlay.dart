import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';

class ExportLoadingOverlay extends StatelessWidget {
  final bool isVisible;
  final String message;
  final VoidCallback? onCancel;
  final double progress;

  const ExportLoadingOverlay({
    super.key,
    required this.isVisible,
    this.message = 'Sedang memproses...',
    this.onCancel,
    this.progress = -1,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Material(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.picture_as_pdf,
                    size: 32,
                    color: context.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: 48,
                  height: 48,
                  child: progress >= 0
                      ? CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 4,
                          backgroundColor: context.colorScheme.surfaceVariant,
                        )
                      : const CircularProgressIndicator(strokeWidth: 4),
                ),

                const SizedBox(height: 16),

                Text(
                  message,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  'Mohon tunggu sebentar...',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (progress >= 0 && progress < 1.0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).round()}%',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],

                if (onCancel != null) ...[
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colorScheme.error,
                    ),
                    child: const Text('Batal'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

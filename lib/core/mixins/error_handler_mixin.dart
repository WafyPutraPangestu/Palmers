import 'package:flutter/material.dart';
import '../widgets/app_error_widget.dart';

mixin ErrorHandlerMixin {
  AppErrorWidget getErrorWidgetFromMessage(
    String message, {
    VoidCallback? onRetry,
    VoidCallback? onBack,
    bool showBackButton = false,
  }) {
    final lowerCaseMessage = message.toLowerCase();

    if (_isNetworkError(lowerCaseMessage)) {
      return AppErrorWidget.network(
        message: message,
        onRetry: onRetry,
        showBackButton: showBackButton,
      );
    }

    if (_isNotFoundError(lowerCaseMessage)) {
      return AppErrorWidget.notFound(
        title: 'Data Tidak Ditemukan',
        message: message,
        onRetry: onRetry,
        onBack: onBack,
      );
    }

    if (_isUnauthorizedError(lowerCaseMessage)) {
      return AppErrorWidget.unauthorized(
        message: message,
        onRetry: onRetry,
        onBack: onBack,
      );
    }

    if (_isForbiddenError(lowerCaseMessage)) {
      return AppErrorWidget.forbidden(message: message, onBack: onBack);
    }

    if (_isValidationError(lowerCaseMessage)) {
      return AppErrorWidget.validation(message: message, onRetry: onRetry);
    }

    return AppErrorWidget.server(
      message: message,
      onRetry: onRetry,
      showBackButton: showBackButton,
    );
  }

  Widget getErrorSliverFromMessage(
    String message, {
    VoidCallback? onRetry,
    VoidCallback? onBack,
    bool showBackButton = false,
  }) {
    final errorWidget = getErrorWidgetFromMessage(
      message,
      onRetry: onRetry,
      onBack: onBack,
      showBackButton: showBackButton,
    );

    return errorWidget.toSliver();
  }

  Widget buildErrorWithExistingData<T>({
    required List<T> existingData,
    required String errorMessage,
    required Widget Function(List<T>) dataBuilder,
    required Widget Function(String) errorFooterBuilder,
  }) {
    if (existingData.isEmpty) {
      return getErrorWidgetFromMessage(errorMessage);
    }

    return Column(
      children: [
        Expanded(child: dataBuilder(existingData)),
        errorFooterBuilder(errorMessage),
      ],
    );
  }

  Widget buildLoadMoreErrorFooter(
    BuildContext context,
    String errorMessage, {
    VoidCallback? onRetry,
  }) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'Gagal Memuat Data Lanjutan',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            errorMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Coba Lagi'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildInlineError(
    BuildContext context,
    String errorMessage, {
    String title = 'Terjadi Kesalahan',
    VoidCallback? onRetry,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: Theme.of(context).colorScheme.error,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ],
      ),
    );
  }

  bool _isNetworkError(String message) {
    return message.contains('koneksi') ||
        message.contains('network') ||
        message.contains('timeout') ||
        message.contains('internet') ||
        message.contains('connection');
  }

  bool _isNotFoundError(String message) {
    return message.contains('tidak ditemukan') ||
        message.contains('not found') ||
        message.contains('404');
  }

  bool _isUnauthorizedError(String message) {
    return message.contains('unauthorized') ||
        message.contains('401') ||
        message.contains('akses ditolak');
  }

  bool _isForbiddenError(String message) {
    return message.contains('forbidden') ||
        message.contains('403') ||
        message.contains('dilarang');
  }

  bool _isValidationError(String message) {
    return message.contains('validation') ||
        message.contains('422') ||
        message.contains('validasi');
  }
}

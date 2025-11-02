import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

enum ErrorWidgetType {
  general,
  network,
  notFound,
  validation,
  server,
  empty,
  unauthorized,
  forbidden,
}

class AppErrorWidget extends StatelessWidget {
  final ErrorWidgetType type;
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onRetry;
  final VoidCallback? onBack;
  final Widget? customIcon;
  final List<Widget>? additionalActions;
  final bool showBackButton;
  final bool showRetryButton;
  final EdgeInsetsGeometry? padding;
  final double? iconSize;

  const AppErrorWidget({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.buttonText,
    this.onRetry,
    this.onBack,
    this.customIcon,
    this.additionalActions,
    this.showBackButton = false,
    this.showRetryButton = true,
    this.padding,
    this.iconSize,
  });

  factory AppErrorWidget.network({
    String? message,
    VoidCallback? onRetry,
    bool showBackButton = false,
  }) {
    return AppErrorWidget(
      type: ErrorWidgetType.network,
      title: 'Tidak Ada Koneksi',
      message: message ?? 'Periksa koneksi internet Anda dan coba lagi',
      buttonText: 'Coba Lagi',
      onRetry: onRetry,
      showBackButton: showBackButton,
    );
  }

  factory AppErrorWidget.notFound({
    String? title,
    String? message,
    VoidCallback? onBack,
    VoidCallback? onRetry,
  }) {
    return AppErrorWidget(
      type: ErrorWidgetType.notFound,
      title: title ?? 'Tidak Ditemukan',
      message: message ?? 'Data yang Anda cari tidak ditemukan',
      buttonText: 'Kembali',
      onBack: onBack,
      onRetry: onRetry,
      showBackButton: true,
      showRetryButton: onRetry != null,
    );
  }

  factory AppErrorWidget.server({
    String? message,
    VoidCallback? onRetry,
    bool showBackButton = false,
  }) {
    return AppErrorWidget(
      type: ErrorWidgetType.server,
      title: 'Ups! Ada Masalah',
      message: message ?? 'Terjadi kesalahan pada server. Silakan coba lagi',
      buttonText: 'Coba Lagi',
      onRetry: onRetry,
      showBackButton: showBackButton,
    );
  }

  factory AppErrorWidget.unauthorized({
    String? message,
    VoidCallback? onRetry,
    VoidCallback? onBack,
  }) {
    return AppErrorWidget(
      type: ErrorWidgetType.unauthorized,
      title: 'Akses Ditolak',
      message:
          message ?? 'Anda tidak memiliki izin untuk mengakses halaman ini',
      buttonText: 'Masuk',
      onRetry: onRetry,
      onBack: onBack,
      showBackButton: true,
    );
  }

  factory AppErrorWidget.forbidden({String? message, VoidCallback? onBack}) {
    return AppErrorWidget(
      type: ErrorWidgetType.forbidden,
      title: 'Akses Dilarang',
      message:
          message ?? 'Anda tidak memiliki izin untuk melakukan tindakan ini',
      buttonText: 'Kembali',
      onBack: onBack,
      showBackButton: true,
      showRetryButton: false,
    );
  }

  factory AppErrorWidget.validation({String? message, VoidCallback? onRetry}) {
    return AppErrorWidget(
      type: ErrorWidgetType.validation,
      title: 'Data Tidak Valid',
      message: message ?? 'Harap periksa kembali data yang Anda masukkan',
      buttonText: 'Coba Lagi',
      onRetry: onRetry,
    );
  }

  factory AppErrorWidget.empty({
    String? title,
    String? message,
    VoidCallback? onRetry,
    String? buttonText,
  }) {
    return AppErrorWidget(
      type: ErrorWidgetType.empty,
      title: title ?? 'Belum Ada Data',
      message: message ?? 'Data belum tersedia saat ini',
      buttonText: buttonText ?? 'Muat Ulang',
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: padding ?? const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcon(context),
            const SizedBox(height: 24),
            _buildTitle(context),
            const SizedBox(height: 12),
            _buildMessage(context),
            const SizedBox(height: 32),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final Widget icon = customIcon ?? _getDefaultIcon(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _getIconBackgroundColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _getIconColor(context).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: icon,
    );
  }

  Widget _buildTitle(BuildContext context) {
    final displayTitle = title ?? _getDefaultTitle();

    return Text(
      displayTitle,
      style: context.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: context.colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage(BuildContext context) {
    final displayMessage = message ?? _getDefaultMessage();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        displayMessage,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final List<Widget> actions = [];

    if (showBackButton && onBack != null) {
      actions.add(
        OutlinedButton.icon(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          label: const Text('Kembali'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            side: BorderSide(color: context.colorScheme.outline),
          ),
        ),
      );
    }

    if (actions.isNotEmpty &&
        (showRetryButton || additionalActions?.isNotEmpty == true)) {
      actions.add(const SizedBox(width: 16));
    }

    if (showRetryButton && onRetry != null) {
      actions.add(
        FilledButton.icon(
          onPressed: onRetry,
          icon: _getRetryIcon(),
          label: Text(buttonText ?? 'Coba Lagi'),
          style: FilledButton.styleFrom(
            backgroundColor: _getButtonColor(context),
            foregroundColor: _getButtonTextColor(context),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
    }

    if (additionalActions?.isNotEmpty == true) {
      if (actions.isNotEmpty) actions.add(const SizedBox(width: 16));
      actions.addAll(additionalActions!);
    }

    if (actions.isEmpty) return const SizedBox.shrink();

    if (actions.length == 1) return actions.first;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: actions,
    );
  }

  Widget _getDefaultIcon(BuildContext context) {
    final IconData iconData = _getIconData();
    return Icon(iconData, size: iconSize ?? 64, color: _getIconColor(context));
  }

  IconData _getIconData() {
    switch (type) {
      case ErrorWidgetType.network:
        return Icons.wifi_off_rounded;
      case ErrorWidgetType.notFound:
        return Icons.search_off_rounded;
      case ErrorWidgetType.validation:
        return Icons.error_outline_rounded;
      case ErrorWidgetType.server:
        return Icons.dns_rounded;
      case ErrorWidgetType.unauthorized:
        return Icons.lock_outline_rounded;
      case ErrorWidgetType.forbidden:
        return Icons.block_rounded;
      case ErrorWidgetType.empty:
        return Icons.inbox_outlined;
      default:
        return Icons.error_outline_rounded;
    }
  }

  Icon _getRetryIcon() {
    switch (type) {
      case ErrorWidgetType.unauthorized:
        return const Icon(Icons.login);
      case ErrorWidgetType.notFound:
        return const Icon(Icons.arrow_back);
      default:
        return const Icon(Icons.refresh);
    }
  }

  Color _getIconColor(BuildContext context) {
    switch (type) {
      case ErrorWidgetType.network:
        return context.colorScheme.error;
      case ErrorWidgetType.notFound:
        return context.colorScheme.primary;
      case ErrorWidgetType.validation:
        return Colors.orange;
      case ErrorWidgetType.server:
        return context.colorScheme.error;
      case ErrorWidgetType.unauthorized:
        return Colors.orange;
      case ErrorWidgetType.forbidden:
        return context.colorScheme.error;
      case ErrorWidgetType.empty:
        return context.colorScheme.primary;
      default:
        return context.colorScheme.error;
    }
  }

  Color _getIconBackgroundColor(BuildContext context) {
    return _getIconColor(context).withOpacity(0.1);
  }

  Color _getButtonColor(BuildContext context) {
    switch (type) {
      case ErrorWidgetType.network:
      case ErrorWidgetType.server:
        return context.colorScheme.error;
      case ErrorWidgetType.validation:
        return Colors.orange;
      case ErrorWidgetType.unauthorized:
        return context.colorScheme.primary;
      case ErrorWidgetType.forbidden:
        return context.colorScheme.outline;
      default:
        return context.colorScheme.primary;
    }
  }

  Color _getButtonTextColor(BuildContext context) {
    switch (type) {
      case ErrorWidgetType.network:
      case ErrorWidgetType.server:
        return context.colorScheme.onError;
      case ErrorWidgetType.validation:
        return Colors.white;
      case ErrorWidgetType.forbidden:
        return context.colorScheme.onSurface;
      default:
        return context.colorScheme.onPrimary;
    }
  }

  String _getDefaultTitle() {
    switch (type) {
      case ErrorWidgetType.network:
        return 'Tidak Ada Koneksi';
      case ErrorWidgetType.notFound:
        return 'Tidak Ditemukan';
      case ErrorWidgetType.validation:
        return 'Data Tidak Valid';
      case ErrorWidgetType.server:
        return 'Ups! Ada Masalah';
      case ErrorWidgetType.unauthorized:
        return 'Akses Ditolak';
      case ErrorWidgetType.forbidden:
        return 'Akses Dilarang';
      case ErrorWidgetType.empty:
        return 'Belum Ada Data';
      default:
        return 'Terjadi Kesalahan';
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case ErrorWidgetType.network:
        return 'Periksa koneksi internet Anda dan coba lagi';
      case ErrorWidgetType.notFound:
        return 'Data yang Anda cari tidak ditemukan';
      case ErrorWidgetType.validation:
        return 'Harap periksa kembali data yang Anda masukkan';
      case ErrorWidgetType.server:
        return 'Terjadi kesalahan pada server. Silakan coba lagi';
      case ErrorWidgetType.unauthorized:
        return 'Anda perlu masuk untuk mengakses halaman ini';
      case ErrorWidgetType.forbidden:
        return 'Anda tidak memiliki izin untuk melakukan tindakan ini';
      case ErrorWidgetType.empty:
        return 'Data belum tersedia saat ini';
      default:
        return 'Terjadi kesalahan yang tidak diketahui';
    }
  }
}

class SliverAppErrorWidget extends StatelessWidget {
  final AppErrorWidget errorWidget;

  const SliverAppErrorWidget({super.key, required this.errorWidget});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(child: errorWidget);
  }
}

extension AppErrorWidgetExtension on AppErrorWidget {
  SliverAppErrorWidget toSliver() {
    return SliverAppErrorWidget(errorWidget: this);
  }
}

import 'package:flutter/material.dart';
import '../widgets/app_error_widget.dart';
import '../mixins/error_handler_mixin.dart';

class ErrorHandlerUtil with ErrorHandlerMixin {
  ErrorHandlerUtil._();

  static final ErrorHandlerUtil _instance = ErrorHandlerUtil._();
  static ErrorHandlerUtil get instance => _instance;

  factory ErrorHandlerUtil() => _instance;
}

extension ErrorHandlerExtension on State {
  AppErrorWidget getErrorWidget(
    String message, {
    VoidCallback? onRetry,
    VoidCallback? onBack,
    bool showBackButton = false,
  }) {
    return ErrorHandlerUtil.instance.getErrorWidgetFromMessage(
      message,
      onRetry: onRetry,
      onBack: onBack,
      showBackButton: showBackButton,
    );
  }

  Widget getErrorSliver(
    String message, {
    VoidCallback? onRetry,
    VoidCallback? onBack,
    bool showBackButton = false,
  }) {
    return ErrorHandlerUtil.instance.getErrorSliverFromMessage(
      message,
      onRetry: onRetry,
      onBack: onBack,
      showBackButton: showBackButton,
    );
  }

  Widget buildInlineError(
    String message, {
    String title = 'Terjadi Kesalahan',
    VoidCallback? onRetry,
  }) {
    return ErrorHandlerUtil.instance.buildInlineError(
      context,
      message,
      title: title,
      onRetry: onRetry,
    );
  }

  Widget buildLoadMoreError(String message, {VoidCallback? onRetry}) {
    return ErrorHandlerUtil.instance.buildLoadMoreErrorFooter(
      context,
      message,
      onRetry: onRetry,
    );
  }
}

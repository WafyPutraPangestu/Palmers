import 'package:flutter/material.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get size => MediaQuery.of(this).size;
  double get width => MediaQuery.of(this).size.width;
  double get height => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;

  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1024;
  bool get isDesktop => width >= 1024;

  bool get isSmallScreen => width < 360;
  bool get isLargeScreen => width > 800;

  bool get isPortrait => height > width;
  bool get isLandscape => width > height;

  NavigatorState get navigator => Navigator.of(this);

  void pop<T extends Object?>([T? result]) {
    Navigator.of(this).pop(result);
  }

  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.of(this).pushNamed<T>(routeName, arguments: arguments);
  }

  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return Navigator.of(this).pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
    Color? backgroundColor,
    Color? textColor,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: textColor)),
        duration: duration,
        action: action,
        backgroundColor: backgroundColor,
      ),
    );
  }

  void showSuccessSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showSnackBar(
      message,
      duration: duration,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  void showErrorSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 5),
  }) {
    showSnackBar(
      message,
      duration: duration,
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
    );
  }

  void showWarningSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    showSnackBar(
      message,
      duration: duration,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
    );
  }

  void hideKeyboard() {
    FocusScope.of(this).unfocus();
  }

  void requestFocus(FocusNode focusNode) {
    FocusScope.of(this).requestFocus(focusNode);
  }

  Future<T?> showAppDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      builder: (_) => child,
    );
  }

  Future<T?> showConfirmationDialog<T>({
    required String title,
    required String message,
    String confirmText = 'Ya',
    String cancelText = 'Batal',
    bool isDangerous = false,
  }) {
    return showAppDialog<T>(
      child: AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => pop(false), child: Text(cancelText)),
          TextButton(
            onPressed: () => pop(true),
            style: TextButton.styleFrom(
              foregroundColor: isDangerous ? colorScheme.error : null,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  Future<T?> showAppBottomSheet<T>({
    required Widget child,
    bool isScrollControlled = false,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: this,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => child,
    );
  }

  double get topPadding => padding.top;
  double get bottomPadding => padding.bottom;
  double get leftPadding => padding.left;
  double get rightPadding => padding.right;

  double get availableHeight => height - topPadding - bottomPadding;
  double get availableWidth => width - leftPadding - rightPadding;

  double responsiveValue({
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    if (isDesktop) return desktop;
    if (isTablet) return tablet;
    return mobile;
  }

  T responsiveWidget<T>({required T mobile, T? tablet, T? desktop}) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  int get gridCrossAxisCount {
    if (isDesktop) return 4;
    if (isTablet) return 3;
    return 2;
  }

  double get gridChildAspectRatio {
    if (isDesktop) return 1.2;
    if (isTablet) return 1.1;
    return 1.0;
  }

  EdgeInsets get defaultPadding => const EdgeInsets.all(16);
  EdgeInsets get smallPadding => const EdgeInsets.all(8);
  EdgeInsets get largePadding => const EdgeInsets.all(24);

  EdgeInsets get horizontalPadding =>
      const EdgeInsets.symmetric(horizontal: 16);
  EdgeInsets get verticalPadding => const EdgeInsets.symmetric(vertical: 16);

  BorderRadius get defaultBorderRadius => BorderRadius.circular(12);
  BorderRadius get smallBorderRadius => BorderRadius.circular(8);
  BorderRadius get largeBorderRadius => BorderRadius.circular(20);

  SizedBox get smallSpacing => const SizedBox(height: 8, width: 8);
  SizedBox get defaultSpacing => const SizedBox(height: 16, width: 16);
  SizedBox get largeSpacing => const SizedBox(height: 24, width: 24);
  SizedBox get extraLargeSpacing => const SizedBox(height: 32, width: 32);
}

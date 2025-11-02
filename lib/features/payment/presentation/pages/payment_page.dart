// lib/features/payment/presentation/pages/payment_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:palmers/features/payment/presentation/bloc/payment_event.dart';
import 'package:palmers/features/payment/presentation/bloc/payment_state.dart';
import 'package:palmers/features/payment/presentation/widgets/payment_error_view.dart';
import 'package:palmers/features/payment/presentation/widgets/payment_status_dialog.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_loading_widget.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../cart/presentation/bloc/cart_items_bloc.dart';
import '../../../cart/presentation/bloc/cart_items_event.dart';
import '../../../cart/presentation/bloc/cart_summary_bloc.dart';
import '../../../cart/presentation/bloc/cart_summary_event.dart';

class PaymentPage extends StatefulWidget {
  final int orderId;
  final String snapToken;
  final String? redirectUrl;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.snapToken,
    this.redirectUrl,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage>
    with SingleTickerProviderStateMixin {
  late WebViewController webViewController;
  Timer? _expiredTimer;
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  bool _hasTriedFallback = false;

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

    _initializeWebView();
    _startExpiredTimer();
    _animationController.forward();
  }

  @override
  void dispose() {
    _expiredTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startExpiredTimer() {
    _expiredTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _checkForExpiredPayment();
      } else {
        timer.cancel();
      }
    });
  }

  void _checkForExpiredPayment() async {
    try {
      final result = await webViewController.runJavaScriptReturningResult('''
      (function() {
        const expiredMessages = [
          'transaction has expired',
          'transaksi telah kedaluwarsa',
          'expired',
          'kadaluwarsa',
          'didn\\'t receive the payment on time',
          'tidak menerima pembayaran tepat waktu'
        ];
        const bodyText = document.body.innerText.toLowerCase();
        const hasExpiredMessage = expiredMessages.some(msg => bodyText.includes(msg));
        return hasExpiredMessage;
      })();
    ''');
      if (result == 'true') {
        _handlePaymentExpired();
      }
    } catch (e) {
      AppLogger.error('Error checking expired payment: $e');
    }
  }

  void _handlePaymentExpired() {
    _expiredTimer?.cancel();
    context.read<PaymentBloc>().add(
      UpdatePaymentStatusEvent(
        orderId: widget.orderId,
        transactionStatus: 'expire',
      ),
    );
    _showPaymentExpired();
  }

  void _initializeWebView() {
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(_getCustomUserAgent())
      ..enableZoom(true)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              isLoading = true;
              hasError = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
            _handlePaymentResult(url);
          },
          onWebResourceError: (WebResourceError error) {
            AppLogger.error('WebView error: ${error.description}');
            if (error.description.contains('expired') ||
                error.description.contains('expire')) {
              _handlePaymentExpired();
              return;
            }
            if (error.description.contains('ERR_BLOCKED_BY_ORB')) {
              if (!_hasTriedFallback) {
                _hasTriedFallback = true;
              }
            } else if (error.description.contains(
                  'ERR_INTERNET_DISCONNECTED',
                ) ||
                error.description.contains('ERR_NAME_NOT_RESOLVED')) {
              _showConnectionErrorDialog();
            } else {
              setState(() {
                isLoading = false;
                hasError = true;
                errorMessage = 'Gagal memuat halaman: ${error.description}';
              });
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            if (_isPaymentResultUrl(request.url)) {
              _handlePaymentResult(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );
    _loadUrlWithRetry();
  }

  void _loadUrlWithRetry() async {
    try {
      await webViewController.loadRequest(
        Uri.parse(_getMidtransUrl()),
        headers: _getCustomHeaders(),
      );
    } catch (e) {
      AppLogger.error('Error loading URL: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          hasError = true;
          errorMessage = 'Gagal memuat URL: $e';
        });
      }
    }
  }

  void _showConnectionErrorDialog() {
    AppDialog.showError(
      context,
      title: 'Koneksi Bermasalah',
      message:
          'Tidak dapat terhubung ke server pembayaran. '
          'Periksa koneksi internet Anda dan coba lagi.',
      buttonText: 'Coba Lagi',
    ).then((_) {
      _retryPayment();
    });
  }

  String _getCustomUserAgent() {
    return 'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36 PalmersApp/1.0';
  }

  Map<String, String> _getCustomHeaders() {
    return {
      'Accept':
          'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
      'Accept-Language': 'id-ID,id;q=0.9,en;q=0.8',
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
    };
  }

  String _getMidtransUrl() {
    if (widget.redirectUrl != null && widget.redirectUrl!.isNotEmpty) {
      return widget.redirectUrl!;
    }
    return 'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}';
  }

  bool _isPaymentResultUrl(String url) {
    return url.contains('finish') ||
        url.contains('success') ||
        url.contains('failure') ||
        url.contains('pending') ||
        url.contains('error') ||
        url.contains('cancel') ||
        url.contains('expire') ||
        url.contains('expired');
  }

  void _handlePaymentResult(String url) {
    String transactionStatus = 'pending';
    if (url.contains('finish') || url.contains('success')) {
      transactionStatus = 'settlement';
      _updatePaymentStatusAndShowDialog(transactionStatus, _showPaymentSuccess);
    } else if (url.contains('failure') || url.contains('error')) {
      transactionStatus = 'failure';
      _updatePaymentStatusAndShowDialog(transactionStatus, _showPaymentFailed);
    } else if (url.contains('pending')) {
      transactionStatus = 'pending';
      _updatePaymentStatusAndShowDialog(transactionStatus, _showPaymentPending);
    } else if (url.contains('cancel')) {
      transactionStatus = 'cancel';
      _updatePaymentStatusAndShowDialog(
        transactionStatus,
        _showPaymentCancelled,
      );
    } else if (url.contains('expire') || url.contains('expired')) {
      transactionStatus = 'expire';
      _updatePaymentStatusAndShowDialog(transactionStatus, _showPaymentExpired);
    }
  }

  void _updatePaymentStatusAndShowDialog(
    String transactionStatus,
    VoidCallback showDialog,
  ) {
    context.read<PaymentBloc>().add(
      UpdatePaymentStatusEvent(
        orderId: widget.orderId,
        transactionStatus: transactionStatus,
      ),
    );
    showDialog();
  }

  bool _isRefreshingCart = false;
  Future<void> _refreshCartData() async {
    if (_isRefreshingCart) return;
    _isRefreshingCart = true;
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        context.read<CartItemsBloc>().add(const RefreshCartItemsEvent());
        await Future.delayed(const Duration(milliseconds: 200));
        if (mounted) {
          context.read<CartSummaryBloc>().add(const RefreshCartSummaryEvent());
        }
      }
    } finally {
      _isRefreshingCart = false;
    }
  }

  Future<void> _goToHomeAndRefreshCart() async {
    await _refreshCartData();
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      context.goToHome();
    }
  }

  void _showPaymentSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentStatusDialog(
        title: 'Pembayaran Berhasil!',
        message: 'Terima kasih, pembayaran Anda telah berhasil diproses.',
        icon: Icons.check_circle_rounded,
        iconColor: context.colorScheme.tertiary,
        primaryAction: 'Kembali',
        onPrimaryAction: () async {
          Navigator.of(context).pop();
          await _refreshCartData();
          await _goToHomeAndRefreshCart();
        },
      ),
    );
  }

  void _showPaymentPending() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentStatusDialog(
        title: 'Pembayaran Tertunda',
        message:
            'Pembayaran Anda sedang diproses. Kami akan menginformasikan statusnya segera.',
        icon: Icons.pending_rounded,
        iconColor: Colors.orange,
        primaryAction: 'Lihat Pesanan',
        onPrimaryAction: () async {
          Navigator.of(context).pop();
          await _refreshCartData();
          if (mounted) {
            context.navigateToOrderDetailAfterPayment(
              widget.orderId.toString(),
            );
          }
        },
        secondaryAction: 'Kembali',
        onSecondaryAction: () async {
          Navigator.of(context).pop();
          await _goToHomeAndRefreshCart();
        },
      ),
    );
  }

  void _showPaymentFailed() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentStatusDialog(
        title: 'Pembayaran Gagal',
        message: 'Maaf, pembayaran Anda gagal diproses. Silakan coba lagi.',
        icon: Icons.error_rounded,
        iconColor: context.colorScheme.error,
        primaryAction: 'Coba Lagi',
        onPrimaryAction: () {
          Navigator.of(context).pop();
          _retryPayment();
        },
        secondaryAction: 'Kembali',
        onSecondaryAction: () {
          Navigator.of(context).pop();
          _goToHomeAndRefreshCart();
        },
      ),
    );
  }

  void _showPaymentExpired() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentStatusDialog(
        title: 'Transaksi Kadaluwarsa',
        message:
            'Kami tidak menerima pembayaran tepat waktu. Silakan buat pesanan baru.',
        icon: Icons.access_time_rounded,
        iconColor: Colors.orange,
        primaryAction: 'Buat Pesanan Baru',
        onPrimaryAction: () {
          Navigator.of(context).pop();
          _goToHomeAndRefreshCart();
        },
        secondaryAction: 'Kembali',
        onSecondaryAction: () {
          Navigator.of(context).pop();
          _goToHomeAndRefreshCart();
        },
      ),
    );
  }

  void _showPaymentCancelled() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentStatusDialog(
        title: 'Pembayaran Dibatalkan',
        message: 'Anda telah membatalkan proses pembayaran.',
        icon: Icons.cancel_rounded,
        iconColor: context.colorScheme.onSurfaceVariant,
        primaryAction: 'Coba Lagi',
        onPrimaryAction: () {
          Navigator.of(context).pop();
          _retryPayment();
        },
        secondaryAction: 'Kembali',
        onSecondaryAction: () {
          Navigator.of(context).pop();
          _goToHomeAndRefreshCart();
        },
      ),
    );
  }

  void _retryPayment() {
    setState(() {
      isLoading = true;
      hasError = false;
      _hasTriedFallback = false;
    });
    webViewController.loadRequest(
      Uri.parse(_getMidtransUrl()),
      headers: _getCustomHeaders(),
    );
  }

  void _openInBrowser() async {
    final url = _getMidtransUrl();
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
          webViewConfiguration: const WebViewConfiguration(
            enableJavaScript: true,
            enableDomStorage: true,
          ),
        );
        if (launched && mounted) {
          _showBrowserPaymentDialog();
        } else {
          _tryAlternativeBrowserLaunch(url);
        }
      } else {
        _tryAlternativeBrowserLaunch(url);
      }
    } catch (e) {
      AppLogger.error('Error launching browser: $e');
      _tryAlternativeBrowserLaunch(url);
    }
  }

  void _tryAlternativeBrowserLaunch(String url) async {
    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.platformDefault,
      );
      if (launched && mounted) {
        _showBrowserPaymentDialog();
        return;
      }
      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.inAppWebView,
        webViewConfiguration: const WebViewConfiguration(
          enableJavaScript: true,
          enableDomStorage: true,
        ),
      );
      if (mounted) {
        _showBrowserPaymentDialog();
      }
    } catch (e) {
      AppLogger.error('All browser launch methods failed: $e');
      if (mounted) {
        _showBrowserUnavailableDialog(url);
      }
    }
  }

  void _showBrowserUnavailableDialog(String url) {
    AppDialog.show(
      context,
      child: Container(
        padding: context.defaultPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: context.colorScheme.error),
                context.smallSpacing,
                Expanded(
                  child: Text(
                    'Browser Tidak Tersedia',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            context.defaultSpacing,
            Text(
              'Tidak dapat membuka browser eksternal. Anda dapat:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            context.smallSpacing,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• Salin link pembayaran secara manual',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '• Refresh halaman ini',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '• Restart aplikasi',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            context.defaultSpacing,
            Container(
              padding: context.smallPadding,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceVariant,
                borderRadius: context.smallBorderRadius,
              ),
              child: SelectableText(
                url,
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: 'monospace',
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            context.largeSpacing,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppTextButton(
                  text: 'Salin Link',
                  onPressed: () {
                    Navigator.of(context).pop();
                    _copyUrlToClipboard(url);
                  },
                ),
                context.smallSpacing,
                AppButton(
                  text: 'Refresh',
                  onPressed: () {
                    Navigator.of(context).pop();
                    _retryPayment();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _copyUrlToClipboard(String url) async {
    try {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        context.showSuccessSnackBar('Link pembayaran berhasil disalin');
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Gagal menyalin link');
      }
    }
  }

  void _showBrowserPaymentDialog() {
    AppDialog.showInfo(
      context,
      title: 'Pembayaran di Browser',
      message:
          'Halaman pembayaran telah dibuka di browser eksternal. '
          'Setelah selesai membayar, kembali ke aplikasi ini untuk melanjutkan.',
    );
  }

  void _checkPaymentStatus() {
    AppDialog.showInfo(
      context,
      title: 'Cek Status Pembayaran',
      message: 'Status pembayaran sedang dicek. Periksa halaman pesanan Anda.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentStatusUpdatedState) {
          context.showSuccessSnackBar('Status pembayaran berhasil diperbarui');
        } else if (state is PaymentErrorState) {
          AppLogger.error('Failed to update payment status: ${state.message}');
          context.showErrorSnackBar(
            'Gagal memperbarui status: ${state.message}',
          );
        }
      },
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        appBar: _buildAppBar(),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Column(
        children: [
          Text(
            'Pembayaran',
            style: AppTextStyles.titleMedium.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Order #${widget.orderId}',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      centerTitle: true,
      backgroundColor: context.colorScheme.surface,
      elevation: 0,
      leading: AppIconButton(
        icon: Icons.close_rounded,
        onPressed: _showExitConfirmationDialog,
        tooltip: 'Tutup',
      ),
      actions: [
        if (!hasError)
          AppIconButton(
            icon: Icons.refresh_rounded,
            onPressed: _retryPayment,
            tooltip: 'Refresh',
          ),
        AppIconButton(
          icon: Icons.open_in_browser_rounded,
          onPressed: _openInBrowser,
          tooltip: 'Buka di Browser',
        ),
        PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'check_status',
              child: Row(
                children: [
                  Icon(Icons.refresh),
                  SizedBox(width: 8),
                  Text('Cek Status'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'check_status') {
              _checkPaymentStatus();
            }
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (hasError) {
      return PaymentErrorView(
        title: 'Gagal Memuat Pembayaran',
        message: errorMessage.isNotEmpty
            ? errorMessage
            : "Terjadi kesalahan saat memuat halaman pembayaran. Silakan coba lagi.",
        onRetry: _retryPayment,
        onOpenInBrowser: _openInBrowser,
        onGoBack: _goToHomeAndRefreshCart,
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Stack(
          children: [
            WebViewWidget(controller: webViewController),
            if (isLoading) _buildLoadingView(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      color: context.colorScheme.surface.withOpacity(0.95),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.colorScheme.primary,
                    context.colorScheme.secondary,
                  ],
                ),
                borderRadius: context.largeBorderRadius,
                boxShadow: [
                  BoxShadow(
                    color: context.colorScheme.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: AppLoadingWidget(size: 24),
            ),
            context.largeSpacing,
            Text(
              'Memuat halaman pembayaran...',
              style: AppTextStyles.titleMedium.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            context.smallSpacing,
            Text(
              'Pesanan #${widget.orderId}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitConfirmationDialog() {
    AppDialog.showConfirmation(
      context,
      title: 'Keluar dari Pembayaran?',
      message:
          'Apakah Anda yakin ingin keluar dari halaman pembayaran? '
          'Proses pembayaran yang sedang berjalan akan dibatalkan.',
      confirmText: 'Keluar',
      cancelText: 'Tetap di Sini',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true) {
        _goToHomeAndRefreshCart();
      }
    });
  }
}

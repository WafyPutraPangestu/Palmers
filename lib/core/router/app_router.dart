import 'package:flutter/material.dart';
import 'package:palmers/core/widgets/main_scaffold.dart';
import 'package:palmers/features/address/presentation/pages/address_list_page.dart';
import 'package:palmers/features/address/presentation/pages/address_upsert_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_order_detail_page.dart';
import 'package:palmers/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:palmers/features/auth/presentation/pages/login_page.dart';
import 'package:palmers/features/auth/presentation/pages/register_page.dart';
import 'package:palmers/features/auth/presentation/pages/reset_password_page.dart';
import 'package:palmers/features/category/presentation/pages/category_list_page.dart';
import 'package:palmers/features/category/presentation/pages/category_detail_page.dart';
import 'package:palmers/features/cart/presentation/pages/cart_page.dart';
import 'package:palmers/features/checkout/presentation/pages/checkout_page.dart';
import 'package:palmers/features/orders/presentation/pages/order_detail_page.dart';
import 'package:palmers/features/orders/presentation/pages/order_list_page.dart';
import 'package:palmers/features/orders/presentation/pages/order_tracking_page.dart';
import 'package:palmers/features/payment/presentation/pages/payment_page.dart';
import 'package:palmers/features/products/presentation/pages/product_detail_page.dart';
import 'package:palmers/features/products/presentation/pages/product_list_page.dart';
import 'package:palmers/features/profile/presentation/pages/profile_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_product_upsert_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_product_list_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_category_upsert_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_category_list_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_order_list_page.dart';
import 'package:palmers/features/admin/presentation/pages/admin_transaction_list_page.dart';
import 'package:palmers/features/rating/presentation/pages/product_rating_list_page.dart';
import 'package:palmers/features/rating/presentation/pages/rating_detail_page.dart';
import 'package:palmers/features/rating/presentation/pages/rating_upsert_page.dart';
import 'package:palmers/features/rating/presentation/pages/user_rating_list_page.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Route names (tambahkan route admin)
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  // Admin routes
  static const String adminProductUpsert = '/admin/product/upsert';
  static const String adminProducts = '/admin/products';
  static const String adminCategoryUpsert = '/admin/category/upsert';
  static const String adminCategories = '/admin/categories';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetail = '/admin/order-detail';
  static const String adminTransactions = '/admin/transactions';

  // User routes
  static const String categories = '/categories';
  static const String categoryDetail = '/category-detail';
  static const String products = '/products';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String profile = '/profile';
  static const String orders = '/orders';
  static const String orderDetail = '/order-detail';
  static const String orderTracking = '/order-tracking';
  static const String addresses = '/addresses';
  static const String addressUpsert = '/address/upsert';
  static const String payment = '/payment';

  static const String ratings = '/ratings';
  static const String ratingDetail = '/rating-detail';
  static const String ratingUpsert = '/rating/upsert';
  static const String productRatings = '/product-ratings';

  static const String initialRoute = login;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _buildPageRoute(const MainScaffold(), settings);

      case login:
        return _buildPageRoute(const LoginPage(), settings);

      case register:
        return _buildPageRoute(const RegisterPage(), settings);

      case forgotPassword:
        return _buildPageRoute(const ForgotPasswordPage(), settings);

      case resetPassword:
        final args = settings.arguments as Map<String, String>?;
        return _buildPageRoute(
          ResetPasswordPage(
            email: args?['email'] ?? '',
            token: args?['token'] ?? '',
          ),
          settings,
        );

      // Admin routes
      case adminProductUpsert:
        final productId = settings.arguments as String?;
        return _buildPageRoute(
          AdminProductUpsertPage(productId: productId),
          settings,
        );

      case adminProducts:
        return _buildPageRoute(const AdminProductListPage(), settings);

      case adminCategoryUpsert:
        final categoryId = settings.arguments as int?;
        return _buildPageRoute(
          AdminCategoryUpsertPage(categoryId: categoryId),
          settings,
        );

      case adminCategories:
        return _buildPageRoute(const AdminCategoryListPage(), settings);

      case adminOrders:
        return _buildPageRoute(const AdminOrderListPage(), settings);

      case adminTransactions:
        return _buildPageRoute(const AdminTransactionListPage(), settings);
      case adminOrderDetail:
        final orderId = settings.arguments as String;
        return _buildPageRoute(
          AdminOrderDetailPage(orderId: orderId),
          settings,
        );

      // User routes (existing ones)
      case categories:
        return _buildPageRoute(const CategoryListPage(), settings);

      case categoryDetail:
        final slug = settings.arguments as String;
        return _buildPageRoute(CategoryDetailPage(slug: slug), settings);

      case products:
        return _buildPageRoute(const ProductListPage(), settings);

      case productDetail:
        final productId = settings.arguments as String;
        return _buildPageRoute(
          ProductDetailPage(productId: productId),
          settings,
        );

      case cart:
        return _buildPageRoute(const CartPage(), settings);

      case checkout:
        final args = settings.arguments as Map<String, dynamic>;
        final selectedIds = args['selectedCartItemIds'] as List<int>;
        return MaterialPageRoute(
          builder: (_) => CheckoutPage(selectedCartItemIds: selectedIds),
        );

      case payment:
        final args = settings.arguments as Map<String, dynamic>;
        final orderId = args['order_id'] as int;
        final snapToken = args['snap_token'] as String;
        final redirectUrl = args['redirect_url'] as String?;
        return _buildPageRoute(
          PaymentPage(
            orderId: orderId,
            snapToken: snapToken,
            redirectUrl: redirectUrl,
          ),
          settings,
        );

      case profile:
        return _buildPageRoute(const ProfilePage(), settings);

      case orders:
        return _buildPageRoute(const OrderListPage(), settings);

      case orderDetail:
        final orderId = settings.arguments as String;
        return _buildPageRoute(OrderDetailPage(orderId: orderId), settings);

      case orderTracking:
        final orderId = settings.arguments as String;
        return _buildPageRoute(OrderTrackingPage(orderId: orderId), settings);

      case addresses:
        return _buildPageRoute(const AddressListPage(), settings);

      case addressUpsert:
        final addressId = settings.arguments as int?;
        return _buildPageRoute(
          AddressUpsertPage(addressId: addressId),
          settings,
        );
      case ratings:
        return _buildPageRoute(const UserRatingListPage(), settings);

      case ratingDetail:
        final ratingId = settings.arguments as int;
        return _buildPageRoute(RatingDetailPage(ratingId: ratingId), settings);

      case ratingUpsert:
        final args = settings.arguments as Map<String, dynamic>?;
        final productId = args?['product_id'] as int?;
        final ratingId = args?['rating_id'] as int?;
        return _buildPageRoute(
          RatingUpsertPage(productId: productId, ratingId: ratingId),
          settings,
        );

      case productRatings:
        final args = settings.arguments as Map<String, dynamic>;
        final productId = args['product_id'] as int;
        final productName = args['product_name'] as String;
        return _buildPageRoute(
          ProductRatingListPage(productId: productId, productName: productName),
          settings,
        );

      default:
        return onUnknownRoute(settings);
    }
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return _buildPageRoute(
      const Scaffold(body: Center(child: Text('Halaman tidak ditemukan'))),
      settings,
    );
  }

  static PageRoute<T> _buildPageRoute<T extends Object?>(
    Widget page,
    RouteSettings settings, {
    bool fullscreenDialog = false,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      fullscreenDialog: fullscreenDialog,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

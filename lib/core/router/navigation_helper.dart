import 'package:flutter/material.dart';
import 'app_router.dart';

class NavigationHelper {
  static NavigatorState get _navigator => AppRouter.navigatorKey.currentState!;

  static Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _navigator.pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return _navigator.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  static Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String newRouteName,
    RoutePredicate predicate, {
    Object? arguments,
  }) {
    return _navigator.pushNamedAndRemoveUntil<T>(
      newRouteName,
      predicate,
      arguments: arguments,
    );
  }

  static void pop<T extends Object?>([T? result]) {
    return _navigator.pop<T>(result);
  }

  static void popUntil(RoutePredicate predicate) {
    return _navigator.popUntil(predicate);
  }

  static bool canPop() => _navigator.canPop();

  static Future<bool> maybePop<T extends Object?>([T? result]) {
    return _navigator.maybePop<T>(result);
  }

  static Future<void> goToHome() {
    return pushReplacementNamed(AppRouter.home);
  }

  static Future<void> goToLogin() {
    return pushReplacementNamed(AppRouter.login);
  }

  static Future<void> navigateToHomeAfterLogin() {
    return pushNamedAndRemoveUntil(AppRouter.home, (route) => false);
  }

  static Future<void> goToLoginAndClearHistory() {
    return pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
  }

  static Future<void> goToRegister() {
    return pushNamed(AppRouter.register);
  }

  static Future<void> goToRegisterAndClearHistory() {
    return pushNamedAndRemoveUntil(AppRouter.register, (route) => false);
  }

  static Future<void> goToForgotPassword() {
    return pushNamed(AppRouter.forgotPassword);
  }

  static Future<void> goToResetPassword({
    required String email,
    required String token,
  }) {
    return pushNamed(
      AppRouter.resetPassword,
      arguments: {'email': email, 'token': token},
    );
  }

  static Future<void> goToCategories() {
    return pushNamed(AppRouter.categories);
  }

  static Future<void> goToCategoryDetail(String slug) {
    return pushNamed(AppRouter.categoryDetail, arguments: slug);
  }

  static Future<void> goToProducts() {
    return pushNamed(AppRouter.products);
  }

  static Future<void> goToProductDetail(String productId) {
    return pushNamed(AppRouter.productDetail, arguments: productId);
  }

  static Future<void> goToCart() {
    return pushNamed(AppRouter.cart);
  }

  static Future<void> goToCheckout({required List<int> selectedCartItemIds}) {
    return pushNamed(
      AppRouter.checkout,
      arguments: {'selectedCartItemIds': selectedCartItemIds},
    );
  }

  static Future<void> goToPayment({
    required int orderId,
    required String snapToken,
    required String redirectUrl,
  }) {
    return pushNamed(
      AppRouter.payment,
      arguments: {
        'order_id': orderId,
        'snap_token': snapToken,
        'redirect_url': redirectUrl,
      },
    );
  }

  static Future<void> goToProfile() {
    return pushNamed(AppRouter.profile);
  }

  static Future<void> goToOrders() {
    return pushNamed(AppRouter.orders);
  }

  static Future<void> goToOrderDetail(String orderId) {
    return pushNamed(AppRouter.orderDetail, arguments: orderId);
  }

  static Future<void> goToAdminProductUpsert({String? productId}) {
    return pushNamed(AppRouter.adminProductUpsert, arguments: productId);
  }

  static Future<void> goToAdminProducts() {
    return pushNamed(AppRouter.adminProducts);
  }

  static Future<void> goToAdminCategoryUpsert({int? categoryId}) {
    return pushNamed(AppRouter.adminCategoryUpsert, arguments: categoryId);
  }

  static Future<void> goToAdminCategories() {
    return pushNamed(AppRouter.adminCategories);
  }

  static Future<void> goToAdminOrders() {
    return pushNamed(AppRouter.adminOrders);
  }

  static Future<void> goToAdminOrderDetail(String orderId) {
    return pushNamed(AppRouter.adminOrderDetail, arguments: orderId);
  }

  static Future<void> goToAdminTransactions() {
    return pushNamed(AppRouter.adminTransactions);
  }

  static Future<void> navigateToOrderDetailAfterPayment(String orderId) async {
    await pushNamedAndRemoveUntil(AppRouter.home, (route) => false);

    await pushNamed(AppRouter.orderDetail, arguments: orderId);
  }

  static Future<void> goToOrderTracking(String orderId) {
    return pushNamed(AppRouter.orderTracking, arguments: orderId);
  }

  static Future<void> clearAndGoTo(String routeName, {Object? arguments}) {
    return pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static Future<void> goToAddresses() {
    return pushNamed(AppRouter.addresses);
  }

  static Future<dynamic> goToAddressUpsert({int? addressId}) {
    return pushNamed(AppRouter.addressUpsert, arguments: addressId);
  }

  static Future<void> goToRatings() {
    return pushNamed(AppRouter.ratings);
  }

  static Future<void> goToRatingDetail(int ratingId) {
    return pushNamed(AppRouter.ratingDetail, arguments: ratingId);
  }

  static Future<void> goToRatingUpsert({int? productId, int? ratingId}) {
    return pushNamed(
      AppRouter.ratingUpsert,
      arguments: {
        if (productId != null) 'product_id': productId,
        if (ratingId != null) 'rating_id': ratingId,
      },
    );
  }

  static Future<void> goToProductRatings({
    required int productId,
    required String productName,
  }) {
    return pushNamed(
      AppRouter.productRatings,
      arguments: {'product_id': productId, 'product_name': productName},
    );
  }
}

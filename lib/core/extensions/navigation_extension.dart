// lib/core/extensions/navigation_extension.dart
import 'package:flutter/material.dart';
import 'package:palmers/core/router/navigation_helper.dart';

extension NavigationExtension on BuildContext {
  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return NavigationHelper.pushNamed<T>(routeName, arguments: arguments);
  }

  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return NavigationHelper.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  void pop<T extends Object?>([T? result]) {
    NavigationHelper.pop<T>(result);
  }

  bool canPop() => NavigationHelper.canPop();

  Future<void> goToHome() => NavigationHelper.goToHome();
  Future<void> goToLogin() => NavigationHelper.goToLogin();
  Future<void> goToLoginAndClearHistory() =>
      NavigationHelper.goToLoginAndClearHistory();

  Future<void> goToRegister() => NavigationHelper.goToRegister();
  Future<void> goToRegisterAndClearHistory() =>
      NavigationHelper.goToRegisterAndClearHistory();
  Future<void> goToForgotPassword() => NavigationHelper.goToForgotPassword();
  Future<void> goToHomeAfterLogin() =>
      NavigationHelper.navigateToHomeAfterLogin();
  Future<void> goToResetPassword({
    required String email,
    required String token,
  }) {
    return NavigationHelper.goToResetPassword(email: email, token: token);
  }

  Future<void> goToCategories() => NavigationHelper.goToCategories();
  Future<void> goToCategoryDetail(String slug) =>
      NavigationHelper.goToCategoryDetail(slug);
  Future<void> goToProducts() => NavigationHelper.goToProducts();
  Future<void> goToProductDetail(String productId) =>
      NavigationHelper.goToProductDetail(productId);
  Future<void> goToCart() => NavigationHelper.goToCart();
  Future<void> goToCheckout({required List<int> selectedCartItemIds}) =>
      NavigationHelper.goToCheckout(selectedCartItemIds: selectedCartItemIds);
  Future<void> goToPayment({
    required int orderId,
    required String snapToken,
    required String redirectUrl,
  }) {
    return NavigationHelper.goToPayment(
      orderId: orderId,
      snapToken: snapToken,
      redirectUrl: redirectUrl,
    );
  }

  Future<void> goToProfile() => NavigationHelper.goToProfile();
  Future<void> goToOrders() => NavigationHelper.goToOrders();
  Future<void> goToOrderDetail(String orderId) =>
      NavigationHelper.goToOrderDetail(orderId);

  // Updated method untuk navigasi setelah payment
  Future<void> navigateToOrderDetailAfterPayment(String orderId) =>
      NavigationHelper.navigateToOrderDetailAfterPayment(orderId);

  Future<void> goToOrderTracking(String orderId) =>
      NavigationHelper.goToOrderTracking(orderId);

  Future<void> goToAddresses() => NavigationHelper.goToAddresses();
  Future<dynamic> goToAddressUpsert({int? addressId}) =>
      NavigationHelper.goToAddressUpsert(addressId: addressId);

  // Admin navigation methods
  Future<void> goToAdminProductUpsert({String? productId}) =>
      NavigationHelper.goToAdminProductUpsert(productId: productId);
  Future<void> goToAdminProducts() => NavigationHelper.goToAdminProducts();
  Future<void> goToAdminCategoryUpsert({int? categoryId}) =>
      NavigationHelper.goToAdminCategoryUpsert(categoryId: categoryId);
  Future<void> goToAdminCategories() => NavigationHelper.goToAdminCategories();
  Future<void> goToAdminOrders() => NavigationHelper.goToAdminOrders();
  Future<void> goToAdminOrderDetail(String orderId) =>
      NavigationHelper.goToAdminOrderDetail(orderId);
  Future<void> goToAdminTransactions() =>
      NavigationHelper.goToAdminTransactions();
  Future<void> goToRatings() => NavigationHelper.goToRatings();

  Future<void> goToRatingDetail(int ratingId) =>
      NavigationHelper.goToRatingDetail(ratingId);

  Future<void> goToRatingUpsert({int? productId, int? ratingId}) =>
      NavigationHelper.goToRatingUpsert(
        productId: productId,
        ratingId: ratingId,
      );

  Future<void> goToProductRatings({
    required int productId,
    required String productName,
  }) => NavigationHelper.goToProductRatings(
    productId: productId,
    productName: productName,
  );
}

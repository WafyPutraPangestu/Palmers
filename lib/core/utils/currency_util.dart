import 'package:intl/intl.dart';

class CurrencyUtil {
  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final NumberFormat _rupiahFormatWithDecimal = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 2,
  );

  static final NumberFormat _numberFormat = NumberFormat('#,###', 'id_ID');

  static String formatRupiah(dynamic amount) {
    if (amount == null) return 'Rp0';

    final double value = amount is String
        ? double.tryParse(amount) ?? 0
        : amount.toDouble();
    return _rupiahFormat.format(value);
  }

  static String formatRupiahWithDecimal(dynamic amount) {
    if (amount == null) return 'Rp0,00';

    final double value = amount is String
        ? double.tryParse(amount) ?? 0
        : amount.toDouble();
    return _rupiahFormatWithDecimal.format(value);
  }

  static String formatNumber(dynamic amount) {
    if (amount == null) return '0';

    final double value = amount is String
        ? double.tryParse(amount) ?? 0
        : amount.toDouble();
    return _numberFormat.format(value);
  }

  static double parseRupiah(String rupiahString) {
    final cleanString = rupiahString
        .replaceAll('Rp', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '.');

    return double.tryParse(cleanString) ?? 0;
  }

  static String formatForInput(dynamic amount) {
    if (amount == null) return '0';

    final double value = amount is String
        ? double.tryParse(amount) ?? 0
        : amount.toDouble();
    return _numberFormat.format(value);
  }

  static String formatDiscountPercentage(dynamic percentage) {
    if (percentage == null) return '0%';

    final double value = percentage is String
        ? double.tryParse(percentage) ?? 0
        : percentage.toDouble();
    return '${value.toStringAsFixed(0)}%';
  }

  static double calculateDiscount(
    double originalPrice,
    double discountPercentage,
  ) {
    return originalPrice * (discountPercentage / 100);
  }

  static double calculateDiscountedPrice(
    double originalPrice,
    double discountPercentage,
  ) {
    final discount = calculateDiscount(originalPrice, discountPercentage);
    return originalPrice - discount;
  }

  static String formatPriceWithDiscount(
    double originalPrice,
    double discountPercentage,
  ) {
    final discountedPrice = calculateDiscountedPrice(
      originalPrice,
      discountPercentage,
    );
    return formatRupiah(discountedPrice);
  }

  static String formatSavings(double originalPrice, double discountedPrice) {
    final savings = originalPrice - discountedPrice;
    return 'Hemat ${formatRupiah(savings)}';
  }
}

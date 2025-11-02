import 'package:intl/intl.dart';
import 'dart:math';

extension IntExtensions on int {
  String get formatRupiah {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return formatter.format(this);
  }

  String get formatNumber {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(this);
  }

  String get ordinal {
    if (this >= 11 && this <= 13) return '${this}th';
    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }

  Duration get seconds => Duration(seconds: this);
  Duration get minutes => Duration(minutes: this);
  Duration get hours => Duration(hours: this);
  Duration get days => Duration(days: this);

  String get pluralize => this == 1 ? '' : 's';
}

extension DoubleExtensions on double {
  String get formatRupiah {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return formatter.format(this);
  }

  String get formatRupiahWithDecimal {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 2,
    );
    return formatter.format(this);
  }

  String get formatNumber {
    final formatter = NumberFormat('#,###.##', 'id_ID');
    return formatter.format(this);
  }

  String formatDecimal(int decimalPlaces) {
    return toStringAsFixed(decimalPlaces);
  }

  String get formatPercentage {
    return '${(this * 100).toStringAsFixed(0)}%';
  }

  String formatPercentageWithDecimal(int decimalPlaces) {
    return '${(this * 100).toStringAsFixed(decimalPlaces)}%';
  }

  bool get isWhole => this % 1 == 0;

  double roundToDecimal(int decimalPlaces) {
    num mod = pow(10.0, decimalPlaces);
    return ((this * mod).round().toDouble() / mod);
  }
}

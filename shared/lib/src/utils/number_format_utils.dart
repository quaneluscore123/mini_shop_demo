import 'package:intl/intl.dart';

import '../../shared.dart';

class NumberFormatUtils {
  NumberFormatUtils._();

  static String formatYen(double price) {
    return NumberFormat.currency(symbol: SymbolConstants.yen, decimalDigits: 0).format(price);
  }

  /// Formats an amount in cents, e.g. 199 -> $1.99
  static String formatUsd(int cents) {
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: SymbolConstants.usd,
      decimalDigits: 2,
    ).format(cents / 100);
  }

  static String formatNumber(int number) {
    return NumberFormat(NumberFormatConstants.defaultFormat).format(number);
  }
}

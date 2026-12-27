import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('formatUsd always shows two decimals', () {
    expect(NumberFormatUtils.formatUsd(0), r'$0.00');
    expect(NumberFormatUtils.formatUsd(199), r'$1.99');
    expect(NumberFormatUtils.formatUsd(250), r'$2.50');
    expect(NumberFormatUtils.formatUsd(249999), r'$2,499.99');
  });
}

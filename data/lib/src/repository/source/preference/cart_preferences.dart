import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data.dart';

@LazySingleton()
class CartPreferences with LogMixin {
  CartPreferences(this._sharedPreference);

  final SharedPreferences _sharedPreference;

  List<PreferenceCartItemData> get items {
    final raw = _sharedPreference.getString(SharedPreferenceKeys.cart);
    if (raw == null) {
      return const [];
    }

    try {
      return (json.decode(raw) as List<dynamic>)
          .map((item) => PreferenceCartItemData.fromJson(item as Map<String, dynamic>))
          .where((item) => item.quantity > 0)
          .toList();
    } catch (e) {
      // An unreadable cart must not keep the shop from opening.
      logE('Can not read the saved cart: $e');

      return const [];
    }
  }

  Future<void> saveItems(List<PreferenceCartItemData> items) async {
    final isSaved = items.isEmpty
        ? await _sharedPreference.remove(SharedPreferenceKeys.cart)
        : await _sharedPreference.setString(SharedPreferenceKeys.cart, json.encode(items));
    if (!isSaved) {
      throw StateError('Can not save the cart');
    }
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain.dart';

part 'cart_item.freezed.dart';

@freezed
sealed class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required Product product,
    @Default(1) int quantity,
  }) = _CartItem;

  int get totalInCents => product.priceInCents * quantity;
}

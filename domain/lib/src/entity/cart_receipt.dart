import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_receipt.freezed.dart';

/// What the server answers after a cart was submitted.
@freezed
sealed class CartReceipt with _$CartReceipt {
  const factory CartReceipt({
    required int id,
    required int totalQuantity,
  }) = _CartReceipt;
}

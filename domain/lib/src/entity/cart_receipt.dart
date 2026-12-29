import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_receipt.freezed.dart';

@freezed
sealed class CartReceipt with _$CartReceipt {
  const factory CartReceipt({
    required int id,
    required int totalQuantity,
  }) = _CartReceipt;
}

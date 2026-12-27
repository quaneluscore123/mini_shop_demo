import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_event.dart';

part 'cart_event.freezed.dart';

abstract class CartEvent extends BaseBlocEvent {
  const CartEvent();
}

/// Reads the cart that was saved on the device.
@freezed
sealed class CartRestored extends CartEvent with _$CartRestored {
  const CartRestored._();
  const factory CartRestored() = _CartRestored;
}

/// Adds one unit of [product].
@freezed
sealed class CartProductAdded extends CartEvent with _$CartProductAdded {
  const CartProductAdded._();
  const factory CartProductAdded({
    required Product product,
  }) = _CartProductAdded;
}

/// Removes one unit, but never the last one.
@freezed
sealed class CartItemDecreased extends CartEvent with _$CartItemDecreased {
  const CartItemDecreased._();
  const factory CartItemDecreased({
    required int productId,
  }) = _CartItemDecreased;
}

@freezed
sealed class CartItemRemoved extends CartEvent with _$CartItemRemoved {
  const CartItemRemoved._();
  const factory CartItemRemoved({
    required int productId,
  }) = _CartItemRemoved;
}

@freezed
sealed class CartSubmitted extends CartEvent with _$CartSubmitted {
  const CartSubmitted._();
  const factory CartSubmitted() = _CartSubmitted;
}

/// The user has seen the receipt of the submitted cart.
@freezed
sealed class CartReceiptDismissed extends CartEvent with _$CartReceiptDismissed {
  const CartReceiptDismissed._();
  const factory CartReceiptDismissed() = _CartReceiptDismissed;
}

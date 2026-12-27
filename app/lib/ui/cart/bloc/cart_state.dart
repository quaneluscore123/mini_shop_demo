import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/bloc/base_bloc_state.dart';

part 'cart_state.freezed.dart';

enum CartSubmitStatus { idle, submitting, failure }

@freezed
sealed class CartState extends BaseBlocState with _$CartState {
  const CartState._();
  const factory CartState({
    @Default(<CartItem>[]) List<CartItem> items,
    @Default(CartSubmitStatus.idle) CartSubmitStatus submitStatus,

    /// Set after a successful submit, until the user dismisses it.
    CartReceipt? receipt,
  }) = _CartState;

  bool get isSubmitting => submitStatus == CartSubmitStatus.submitting;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotalInCents => items.fold(0, (sum, item) => sum + item.totalInCents);
}

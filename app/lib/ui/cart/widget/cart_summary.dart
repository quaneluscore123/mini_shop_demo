import 'package:flutter/material.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';
import '../bloc/cart.dart';

/// The subtotal and the submit button below the cart.
class CartSummary extends StatelessWidget {
  const CartSummary({
    required this.state,
    required this.onSubmitted,
    super.key,
  });

  final CartState state;
  final VoidCallback onSubmitted;

  String get _buttonText => switch (state.submitStatus) {
        CartSubmitStatus.idle => S.current.submitCart,
        CartSubmitStatus.submitting => S.current.submittingCart,
        CartSubmitStatus.failure => S.current.tryAgain,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ShopColors.surface,
        border: Border(top: BorderSide(color: ShopColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        Dimens.d20.responsive(),
        Dimens.d24.responsive(),
        Dimens.d20.responsive(),
        0,
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: Dimens.d16.responsive()),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.current.subtotal(state.totalQuantity),
                    style: ShopTextStyles.body(),
                  ),
                ),
                Text(
                  NumberFormatUtils.formatUsd(state.subtotalInCents),
                  style: ShopTextStyles.amount(),
                ),
              ],
            ),
            SizedBox(height: Dimens.d24.responsive()),
            PrimaryButton(
              text: _buttonText,
              isLoading: state.isSubmitting,
              onPressed: onSubmitted,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../app.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String text;
  final VoidCallback? onPressed;

  /// Shows a spinner and ignores taps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final radius = Dimens.d16.responsive();
    final isEnabled = !isLoading && onPressed != null;

    return SizedBox(
      width: double.infinity,
      height: Dimens.d56.responsive(),
      child: PressableShadow(
        borderRadius: radius,
        shadowColor: isEnabled || isLoading ? ShopColors.primaryShadow : ShopColors.disabledShadow,
        isEnabled: isEnabled,
        child: FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: ShopColors.primary,
            foregroundColor: ShopColors.onPrimary,
            disabledBackgroundColor: isLoading ? ShopColors.primary : ShopColors.disabled,
            disabledForegroundColor: ShopColors.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                SizedBox.square(
                  dimension: Dimens.d18.responsive(),
                  child: CircularProgressIndicator(
                    strokeWidth: Dimens.d2.responsive(),
                    color: ShopColors.onPrimary,
                  ),
                ),
                SizedBox(width: Dimens.d12.responsive()),
              ],
              Text(text, style: ShopTextStyles.button()),
            ],
          ),
        ),
      ),
    );
  }
}

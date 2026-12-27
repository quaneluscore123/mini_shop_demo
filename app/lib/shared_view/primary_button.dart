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
    return SizedBox(
      width: double.infinity,
      height: Dimens.d56.responsive(),
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: ShopColors.primary,
          foregroundColor: ShopColors.onPrimary,
          disabledBackgroundColor: isLoading ? ShopColors.primary : ShopColors.disabled,
          disabledForegroundColor: ShopColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.d16.responsive()),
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
    );
  }
}

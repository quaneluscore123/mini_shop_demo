import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class ShopSearchField extends StatelessWidget {
  const ShopSearchField({
    required this.controller,
    required this.onChanged,
    required this.onCleared,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimens.d16.responsive()),
      borderSide: const BorderSide(color: ShopColors.border),
    );

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        style: ShopTextStyles.input(),
        textInputAction: TextInputAction.search,
        cursorColor: ShopColors.primary,
        decoration: InputDecoration(
          hintText: S.current.searchProducts,
          hintStyle: ShopTextStyles.inputHint(),
          filled: true,
          fillColor: ShopColors.surface,
          contentPadding: EdgeInsets.symmetric(vertical: Dimens.d15.responsive()),
          prefixIcon: Icon(
            Icons.search,
            size: Dimens.d28.responsive(),
            color: ShopColors.textMuted,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: S.current.clearSearch,
                  onPressed: onCleared,
                  icon: Icon(
                    Icons.close,
                    size: Dimens.d24.responsive(),
                    color: ShopColors.textMuted,
                  ),
                ),
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: ShopColors.primary),
          ),
        ),
      ),
    );
  }
}

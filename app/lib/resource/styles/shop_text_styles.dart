// ignore_for_file: avoid_hard_coded_text_style
import 'package:flutter/material.dart';

import '../../app.dart';

/// Text styles of the mini shop design.
class ShopTextStyles {
  const ShopTextStyles._();

  static TextStyle title() => _style(Dimens.d28.responsive(), FontWeight.w700, ShopColors.text);
  static TextStyle amount() => _style(Dimens.d24.responsive(), FontWeight.w700, ShopColors.text);
  static TextStyle headline() => _style(Dimens.d22.responsive(), FontWeight.w700, ShopColors.text);
  static TextStyle section() => _style(Dimens.d18.responsive(), FontWeight.w700, ShopColors.text);
  static TextStyle itemTitle() => _style(Dimens.d16.responsive(), FontWeight.w700, ShopColors.text);
  static TextStyle input() => _style(Dimens.d16.responsive(), FontWeight.w400, ShopColors.text);
  static TextStyle inputHint() => _style(Dimens.d16.responsive(), FontWeight.w400, ShopColors.textMuted);
  static TextStyle body() => _style(Dimens.d15.responsive(), FontWeight.w400, ShopColors.textMuted);
  static TextStyle button() => _style(Dimens.d17.responsive(), FontWeight.w700, ShopColors.onPrimary);
  static TextStyle badge() => _style(Dimens.d12.responsive(), FontWeight.w700, ShopColors.onPrimary);
  static TextStyle errorTitle() => _style(Dimens.d15.responsive(), FontWeight.w700, ShopColors.errorText);
  static TextStyle errorBody() => _style(Dimens.d14.responsive(), FontWeight.w400, ShopColors.errorText);

  static TextStyle _style(double size, FontWeight weight, Color color) => TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );
}

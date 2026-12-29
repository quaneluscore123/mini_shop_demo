import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class CartHeader extends StatelessWidget {
  const CartHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.d10.responsive(),
        Dimens.d6.responsive(),
        Dimens.d20.responsive(),
        Dimens.d12.responsive(),
      ),
      child: Row(
        children: [
          CircleIconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back,
              size: Dimens.d32.responsive(),
              color: ShopColors.text,
            ),
          ),
          SizedBox(width: Dimens.d6.responsive()),
          Text(S.current.cart, style: ShopTextStyles.title()),
        ],
      ),
    );
  }
}

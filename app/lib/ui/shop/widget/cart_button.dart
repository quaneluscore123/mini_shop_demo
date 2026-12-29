import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';
import '../../cart/bloc/cart.dart';

/// Opens the cart and shows how many units are in it.
class CartButton extends StatelessWidget {
  const CartButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (previous, current) => previous.totalQuantity != current.totalQuantity,
      builder: (context, state) => CircleIconButton(
        tooltip: S.current.cart,
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: state.totalQuantity > 0,
          backgroundColor: ShopColors.primary,
          largeSize: Dimens.d22.responsive(),
          padding: EdgeInsets.symmetric(horizontal: Dimens.d7.responsive()),
          offset: Offset(Dimens.d8.responsive(), -Dimens.d6.responsive()),
          label: Text('${state.totalQuantity}', style: ShopTextStyles.badge()),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: Dimens.d32.responsive(),
            color: ShopColors.text,
          ),
        ),
      ),
    );
  }
}

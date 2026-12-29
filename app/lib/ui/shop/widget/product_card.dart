import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';
import '../../cart/bloc/cart.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  static double get height => Dimens.d227.responsive();

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.d8.responsive()),
      decoration: BoxDecoration(
        color: ShopColors.surface,
        border: Border.all(color: ShopColors.border),
        borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImage(
            product: product,
            width: double.infinity,
            height: Dimens.d131.responsive(),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: Dimens.d6.responsive()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    product.title,
                    style: ShopTextStyles.itemTitle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: Dimens.d4.responsive()),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          NumberFormatUtils.formatUsd(product.priceInCents),
                          style: ShopTextStyles.section(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _AddButton(product: product),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (previous, current) => previous.isSubmitting != current.isSubmitting,
      builder: (context, state) => SizedBox.square(
        dimension: Dimens.d38.responsive(),
        child: PressableShadow.circle(
          shadowColor: state.isSubmitting ? ShopColors.disabledShadow : ShopColors.primaryShadow,
          isEnabled: !state.isSubmitting,
          child: IconButton.filled(
            tooltip: S.current.addToCart(product.title),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              backgroundColor: ShopColors.primary,
              foregroundColor: ShopColors.onPrimary,
              disabledBackgroundColor: ShopColors.disabled,
              disabledForegroundColor: ShopColors.onPrimary,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: state.isSubmitting
                ? null
                : () => context.read<CartBloc>().add(CartProductAdded(product: product)),
            icon: Icon(Icons.add, size: Dimens.d24.responsive()),
          ),
        ),
      ),
    );
  }
}

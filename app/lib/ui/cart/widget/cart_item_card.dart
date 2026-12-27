import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import '../../../app.dart';

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    required this.item,
    required this.isLocked,
    required this.onIncreased,
    required this.onDecreased,
    required this.onRemoved,
    super.key,
  });

  final CartItem item;

  /// Disables every change, e.g. while the cart is being submitted.
  final bool isLocked;
  final VoidCallback onIncreased;
  final VoidCallback onDecreased;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimens.d12.responsive()),
      decoration: BoxDecoration(
        color: ShopColors.surface,
        border: Border.all(color: ShopColors.border),
        borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
      ),
      child: Row(
        children: [
          ProductImage(
            product: item.product,
            width: Dimens.d102.responsive(),
            height: Dimens.d106.responsive(),
          ),
          SizedBox(width: Dimens.d16.responsive()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.title,
                            style: ShopTextStyles.itemTitle(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: Dimens.d4.responsive()),
                          Text(
                            NumberFormatUtils.formatUsd(item.product.priceInCents),
                            style: ShopTextStyles.body(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox.square(
                      dimension: Dimens.d36.responsive(),
                      child: IconButton(
                        tooltip: S.current.removeFromCart(item.product.title),
                        padding: EdgeInsets.zero,
                        onPressed: isLocked ? null : onRemoved,
                        color: ShopColors.icon,
                        disabledColor: ShopColors.disabled,
                        icon: Icon(Icons.delete_outline, size: Dimens.d24.responsive()),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Dimens.d10.responsive()),
                Row(
                  children: [
                    _buildStepper(),
                    SizedBox(width: Dimens.d8.responsive()),
                    Expanded(
                      child: Text(
                        NumberFormatUtils.formatUsd(item.totalInCents),
                        style: ShopTextStyles.itemTitle(),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Container(
      height: Dimens.d38.responsive(),
      decoration: BoxDecoration(
        color: ShopColors.background,
        border: Border.all(color: ShopColors.border),
        borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            tooltip: S.current.decreaseQuantity,
            onPressed: isLocked || item.quantity <= 1 ? null : onDecreased,
          ),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: Dimens.d36.responsive()),
            child: Text(
              '${item.quantity}',
              style: ShopTextStyles.itemTitle(),
              textAlign: TextAlign.center,
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            tooltip: S.current.increaseQuantity,
            onPressed: isLocked ? null : onIncreased,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Dimens.d37.responsive(),
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        color: ShopColors.primary,
        disabledColor: ShopColors.disabled,
        icon: Icon(icon, size: Dimens.d20.responsive()),
      ),
    );
  }
}

import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../app.dart';
import 'bloc/cart.dart';
import 'widget/cart_item_card.dart';
import 'widget/cart_summary.dart';
import 'widget/submit_error_banner.dart';

/// Shows the app wide [CartBloc], so unlike other pages it does not own a bloc.
@RoutePage()
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final bloc = context.read<CartBloc>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && bloc.state.receipt != null) {
            bloc.add(const CartReceiptDismissed());
          }
        },
        child: Scaffold(
          backgroundColor: ShopColors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: BlocBuilder<CartBloc, CartState>(
                    buildWhen: (previous, current) => previous != current,
                    builder: _buildContent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimens.d10.responsive(),
        Dimens.d6.responsive(),
        Dimens.d20.responsive(),
        Dimens.d12.responsive(),
      ),
      child: Row(
        children: [
          IconButton(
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

  Widget _buildContent(BuildContext context, CartState state) {
    final receipt = state.receipt;
    if (receipt != null) {
      return StatusView(
        icon: CircleAvatar(
          radius: Dimens.d31.responsive(),
          backgroundColor: ShopColors.primary,
          child: Icon(
            Icons.check,
            size: Dimens.d44.responsive(),
            color: ShopColors.onPrimary,
          ),
        ),
        title: S.current.cartSubmitted,
        message: S.current.cartReceipt(receipt.id, receipt.totalQuantity),
        buttonText: S.current.continueShopping,
        onButtonPressed: () => Navigator.of(context).maybePop(),
      );
    }
    if (state.items.isEmpty) {
      return StatusView(
        icon: Icon(
          Icons.shopping_bag_outlined,
          size: Dimens.d60.responsive(),
          color: ShopColors.primary,
        ),
        title: S.current.cartEmpty,
        message: S.current.cartEmptyHint,
        buttonText: S.current.viewProducts,
        onButtonPressed: () => Navigator.of(context).maybePop(),
      );
    }

    return _buildItems(context, state);
  }

  Widget _buildItems(BuildContext context, CartState state) {
    final bloc = context.read<CartBloc>();

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: Dimens.d20.responsive(),
              vertical: Dimens.d14.responsive(),
            ),
            itemCount: state.items.length,
            separatorBuilder: (_, __) => SizedBox(height: Dimens.d14.responsive()),
            itemBuilder: (_, index) {
              final CartItem item = state.items[index];
              final id = item.product.id;

              return CartItemCard(
                key: ValueKey(id),
                item: item,
                isLocked: state.isSubmitting,
                onIncreased: () => bloc.add(CartProductAdded(product: item.product)),
                onDecreased: () => bloc.add(CartItemDecreased(productId: id)),
                onRemoved: () => bloc.add(CartItemRemoved(productId: id)),
              );
            },
          ),
        ),
        if (state.submitStatus == CartSubmitStatus.failure) const SubmitErrorBanner(),
        CartSummary(
          state: state,
          onSubmitted: () => bloc.add(const CartSubmitted()),
        ),
      ],
    );
  }
}

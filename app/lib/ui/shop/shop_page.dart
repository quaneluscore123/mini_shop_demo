import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../app.dart';
import 'bloc/shop.dart';
import 'widget/cart_button.dart';
import 'widget/product_card.dart';
import 'widget/product_row.dart';
import 'widget/shop_list_footer.dart';
import 'widget/shop_search_field.dart';

@RoutePage()
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _ShopPageState();
  }
}

class _ShopPageState extends BasePageState<ShopPage, ShopBloc> {
  final _searchController = TextEditingController();
  // Every keyword starts at the top. The page stays alive below the cart, so returning from there
  // still finds the same position.
  final _scrollController = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    bloc.add(const ShopInitiated());
    _scrollController.addListener(_loadNextPageIfNeeded);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadNextPageIfNeeded() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < ProductCard.height) {
      bloc.add(const ShopNextPageRequested());
    }
  }

  void _clearSearch() {
    _searchController.clear();
    bloc.add(const ShopSearchChanged(query: '', isImmediate: true));
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    // The loaded products may not fill a tall screen, which then can not be scrolled.
    return BlocListener<ShopBloc, ShopState>(
      listenWhen: (previous, current) => previous.nextSkip != current.nextSkip,
      listener: (context, state) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadNextPageIfNeeded();
        }
      }),
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final horizontalPadding = EdgeInsets.symmetric(horizontal: Dimens.d20.responsive());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.red),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: ShopColors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Dimens.d20.responsive(),
                    Dimens.d8.responsive(),
                    Dimens.d12.responsive(),
                    Dimens.d10.responsive(),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(S.current.shop, style: ShopTextStyles.title())),
                      CartButton(
                        onPressed: () => navigator.push(const AppRouteInfo.cart()),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: horizontalPadding,
                  child: ShopSearchField(
                    controller: _searchController,
                    onChanged: (text) => bloc.add(ShopSearchChanged(query: text)),
                    onCleared: _clearSearch,
                  ),
                ),
                Expanded(
                  child: BlocBuilder<ShopBloc, ShopState>(
                    buildWhen: (previous, current) => previous != current,
                    builder: (context, state) => _buildContent(context, state),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ShopState state) {
    switch (state.status) {
      case ShopStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: ShopColors.primary),
        );
      case ShopStatus.failure:
        return StatusView(
          icon: Icon(
            Icons.wifi_off,
            size: Dimens.d56.responsive(),
            color: ShopColors.primary,
          ),
          title: S.current.loadProductsFailed,
          message: S.current.checkConnection,
          buttonText: S.current.tryAgain,
          onButtonPressed: () => bloc.add(const ShopFirstPageRetried()),
        );
      case ShopStatus.success:
        return state.isEmpty
            ? StatusView(
                icon: Icon(
                  Icons.search,
                  size: Dimens.d72.responsive(),
                  color: ShopColors.primary,
                ),
                title: S.current.noProductsFound,
                message: S.current.noProductsFoundHint,
                buttonText: S.current.clearSearch,
                onButtonPressed: _clearSearch,
              )
            : _buildProducts(context, state);
    }
  }

  Widget _buildProducts(BuildContext context, ShopState state) {
    const columnCount = ProductRow.columnCount;
    final products = state.products;
    final rowCount = (products.length / columnCount).ceil();

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        Dimens.d20.responsive(),
        Dimens.d20.responsive(),
        Dimens.d20.responsive(),
        MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: rowCount + 2,
      itemBuilder: (_, index) {
        if (index == 0) {
          return Padding(
            padding: EdgeInsets.only(bottom: Dimens.d16.responsive()),
            child: Text(S.current.products, style: ShopTextStyles.section()),
          );
        }
        if (index > rowCount) {
          return ShopListFooter(
            state: state,
            onRetried: () => bloc.add(const ShopNextPageRequested(isRetry: true)),
          );
        }

        return Padding(
          padding: EdgeInsets.only(top: index == 1 ? 0 : Dimens.d14.responsive()),
          child: ProductRow(
            products: products.skip((index - 1) * columnCount).take(columnCount).toList(),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';
import '../bloc/shop.dart';

class ShopListFooter extends StatelessWidget {
  const ShopListFooter({
    required this.state,
    required this.onRetried,
    super.key,
  });

  final ShopState state;
  final VoidCallback onRetried;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadMoreFailed) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Dimens.d20.responsive()),
        child: Column(
          children: [
            Text(S.current.loadMoreFailed, style: ShopTextStyles.body()),
            TextButton(
              onPressed: onRetried,
              style: TextButton.styleFrom(foregroundColor: ShopColors.primary),
              child: Text(S.current.tryAgain),
            ),
          ],
        ),
      );
    }
    if (!state.isLoadingMore) {
      return SizedBox(height: Dimens.d20.responsive());
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimens.d40.responsive()),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: Dimens.d18.responsive(),
            child: CircularProgressIndicator(
              strokeWidth: Dimens.d3.responsive(),
              color: ShopColors.primary,
            ),
          ),
          SizedBox(width: Dimens.d14.responsive()),
          Text(S.current.loadingMore, style: ShopTextStyles.body()),
        ],
      ),
    );
  }
}

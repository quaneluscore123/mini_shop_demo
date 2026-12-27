import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class SubmitErrorBanner extends StatelessWidget {
  const SubmitErrorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        Dimens.d20.responsive(),
        Dimens.d8.responsive(),
        Dimens.d20.responsive(),
        Dimens.d20.responsive(),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d14.responsive(),
        vertical: Dimens.d10.responsive(),
      ),
      decoration: BoxDecoration(
        color: ShopColors.errorBackground,
        borderRadius: BorderRadius.circular(Dimens.d14.responsive()),
      ),
      child: Row(
        children: [
          Icon(Icons.error, size: Dimens.d26.responsive(), color: ShopColors.error),
          SizedBox(width: Dimens.d8.responsive()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.current.submitCartFailed, style: ShopTextStyles.errorTitle()),
                SizedBox(height: Dimens.d4.responsive()),
                Text(S.current.checkConnection, style: ShopTextStyles.errorBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

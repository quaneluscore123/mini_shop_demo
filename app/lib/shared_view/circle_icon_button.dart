import 'package:flutter/material.dart';

import '../app.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableShadow.circle(
      shadowColor: ShopColors.surfaceShadow,
      child: SizedBox.square(
        dimension: Dimens.d48.responsive(),
        child: IconButton(
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            backgroundColor: ShopColors.surface,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onPressed,
          icon: icon,
        ),
      ),
    );
  }
}

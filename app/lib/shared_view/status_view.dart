import 'package:flutter/material.dart';

import '../app.dart';

/// Full screen message: an icon, a title, a description and one action at the bottom.
class StatusView extends StatelessWidget {
  const StatusView({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onButtonPressed,
    super.key,
  });

  final Widget icon;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onButtonPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: Dimens.d16.responsive()),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimens.d20.responsive()),
        child: Column(
          children: [
            Expanded(
              child: Align(
                // Slightly above the center, as in the design.
                alignment: const Alignment(0, -0.25),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: Dimens.d53.responsive(),
                        backgroundColor: ShopColors.primaryLight,
                        child: icon,
                      ),
                      SizedBox(height: Dimens.d24.responsive()),
                      Text(
                        title,
                        style: ShopTextStyles.headline(),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: Dimens.d8.responsive()),
                      Text(
                        message,
                        style: ShopTextStyles.body(),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PrimaryButton(text: buttonText, onPressed: onButtonPressed),
          ],
        ),
      ),
    );
  }
}

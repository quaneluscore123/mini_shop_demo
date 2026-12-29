import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class FakeLoginButton extends StatelessWidget {
  const FakeLoginButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.current.primaryColor),
      ),
      child: Text(
        S.current.fakeLogin,
        style: AppTextStyles.s14w400Primary(),
      ),
    );
  }
}

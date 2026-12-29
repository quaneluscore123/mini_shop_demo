import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.current.primaryColor),
      ),
      child: Text(
        S.current.logout,
        style: AppTextStyles.s14w400Primary(),
      ),
    );
  }
}

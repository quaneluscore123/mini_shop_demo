import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

import '../../../app.dart';

class LoginFields extends StatelessWidget {
  const LoginFields({
    required this.onEmailChanged,
    required this.onPasswordChanged,
    super.key,
  });

  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onPasswordChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Dimens.d24.responsive(),
      children: [
        AppTextField(
          title: S.current.email,
          hintText: S.current.email,
          onChanged: onEmailChanged,
          keyboardType: TextInputType.emailAddress,
        ),
        AppTextField(
          title: S.current.password,
          hintText: S.current.password,
          onChanged: onPasswordChanged,
          keyboardType: TextInputType.visiblePassword,
        ),
      ],
    );
  }
}

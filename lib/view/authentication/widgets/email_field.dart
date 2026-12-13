import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';

/// Email input used on login, register, forget password and activation.
class EmailField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const EmailField({
    super.key,
    required this.controller,
    this.label = "Email",
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: "abc@gmail.com",
      keyboardType: TextInputType.emailAddress,
      prefixIcon: Icons.email_outlined,
    );
  }
}

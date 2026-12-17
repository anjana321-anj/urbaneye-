import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';

/// Password input with a show / hide eye button.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = "Password",
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool visibility = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      hint: "*******",
      obscureText: visibility,
      prefixIcon: Icons.lock_outline,
      suffix: IconButton(
        onPressed: () => setState(() => visibility = !visibility),
        icon: Icon(visibility ? Icons.visibility : Icons.visibility_off),
      ),
    );
  }
}

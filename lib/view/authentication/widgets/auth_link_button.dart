import 'package:flutter/material.dart';

/// Centered "question? Action" link, e.g. "Don't have an account? Sign up".
class AuthLinkButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const AuthLinkButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: icon == null
          ? TextButton(onPressed: onPressed, child: Text(text))
          : TextButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(text),
            ),
    );
  }
}

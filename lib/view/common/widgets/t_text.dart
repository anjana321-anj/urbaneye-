import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';

/// Text that is shown in the selected language (US-03).
/// Use it like Text: `const TText("Log In")`. Works in const trees because
/// the translation happens when the widget is built.
class TText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      tr(text),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

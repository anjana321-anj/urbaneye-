import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/language_view_model.dart';

/// US-03: EN / नेपाली switch, on the login screen and in settings.
/// After switching, the current home (or login) screen is opened again so
/// every menu, button, category and message uses the new language.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  Future<void> _change(BuildContext context, String code) async {
    await context.read<LanguageViewModel>().setLanguage(code);
    if (!context.mounted) return;
    await RoleRouter.goNext(context);
  }

  @override
  Widget build(BuildContext context) {
    final code = context.watch<LanguageViewModel>().code;
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      segments: const [
        ButtonSegment(value: AppLanguage.english, label: Text("EN")),
        ButtonSegment(value: AppLanguage.nepali, label: Text("नेपाली")),
      ],
      selected: {code},
      onSelectionChanged: (value) => _change(context, value.first),
    );
  }
}

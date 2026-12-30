import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/language_toggle.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-03: language setting (English / नेपाली) in the profile.
class LanguageSettingTile extends StatelessWidget {
  const LanguageSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: Icon(Icons.translate),
      title: TText("Language"),
      trailing: LanguageToggle(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// "──── OR ────" separator.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey, thickness: 1, height: 1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: TText("OR"),
          ),
          Expanded(child: Divider(color: Colors.grey, thickness: 1, height: 1)),
        ],
      ),
    );
  }
}

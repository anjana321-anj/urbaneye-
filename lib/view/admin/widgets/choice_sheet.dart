import 'package:flutter/material.dart';

/// Simple bottom sheet that returns one of [options] (status, severity).
Future<String?> showChoiceSheet(
  BuildContext context, {
  required List<String> options,
  required String Function(String) labelOf,
  String? current,
  Color Function(String)? colorOf,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            ListTile(
              leading: colorOf == null
                  ? null
                  : Icon(Icons.circle, size: 14, color: colorOf(option)),
              title: Text(labelOf(option)),
              trailing: option == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, option),
            ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

/// Search and category filter bar for Waste Admin Dashboard.
class WasteReportSearchBar extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCategoryChanged;

  const WasteReportSearchBar({
    super.key,
    required this.onSearchChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: "Search reports or ward...",
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        DropdownButton<String>(
          hint: const Text("All Types"),
          items: const [
            DropdownMenuItem(value: "All", child: Text("All Types")),
            DropdownMenuItem(value: "Garbage Pile", child: Text("Garbage Pile")),
            DropdownMenuItem(value: "Overflowing Bin", child: Text("Overflow Bin")),
          ],
          onChanged: onCategoryChanged,
        ),
      ],
    );
  }
}

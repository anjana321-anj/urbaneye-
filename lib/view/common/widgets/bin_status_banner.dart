import 'package:flutter/material.dart';

/// Banner widget displaying live fill level of municipal public waste bins.
class BinStatusBanner extends StatelessWidget {
  final String binId;
  final int fillPercentage; // e.g. 85% or 95%

  const BinStatusBanner({
    super.key,
    required this.binId,
    required this.fillPercentage,
  });

  bool get isOverflowing => fillPercentage >= 85;

  @override
  Widget build(BuildContext context) {
    final color = isOverflowing ? Colors.red : Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(isOverflowing ? Icons.warning_amber_rounded : Icons.check_circle_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Bin $binId: $fillPercentage% Full ${isOverflowing ? '(Overflow Alert)' : ''}",
              style: TextStyle(fontWeight: FontWeight.bold, color: color.shade900),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// "Namaste, <name>" banner with the number of verified reports.
class FeedGreeting extends StatelessWidget {
  const FeedGreeting({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    final vm = context.watch<FeedViewModel>();
    final firstName = (user?.name ?? "").split(" ").first;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${tr("Namaste")}${firstName.isEmpty ? '' : ', $firstName'} 👋",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${vm.feed.length} ${tr("verified report(s)")}${vm.hasFilters ? ' · ${tr("filtered")}' : ''}",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.location_city, color: Colors.white54, size: 40),
        ],
      ),
    );
  }
}

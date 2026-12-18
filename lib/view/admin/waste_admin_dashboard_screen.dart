import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-33: Waste Management Department Admin Dashboard Overview.
class WasteAdminDashboardScreen extends StatefulWidget {
  const WasteAdminDashboardScreen({super.key});

  @override
  State<WasteAdminDashboardScreen> createState() => _WasteAdminDashboardScreenState();
}

class _WasteAdminDashboardScreenState extends State<WasteAdminDashboardScreen> {
  int _selectedWard = 0; // 0 = All Wards

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Waste Admin Dashboard"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Ward Filter:", style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButton<int>(
                  value: _selectedWard,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text("All Wards")),
                    DropdownMenuItem(value: 1, child: Text("Ward 1")),
                    DropdownMenuItem(value: 2, child: Text("Ward 2")),
                    DropdownMenuItem(value: 3, child: Text("Ward 3")),
                    DropdownMenuItem(value: 4, child: Text("Ward 4")),
                  ],
                  onChanged: (v) => setState(() => _selectedWard = v!),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: const [
                _StatCard(title: "Active Garbage Piles", value: "14", icon: Icons.delete, color: Colors.orange),
                _StatCard(title: "Overflowing Bins", value: "8", icon: Icons.delete_forever, color: Colors.red),
                _StatCard(title: "Trucks Active", value: "6/8", icon: Icons.local_shipping, color: Colors.blue),
                _StatCard(title: "Resolved Today", value: "22", icon: Icons.check_circle, color: Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}

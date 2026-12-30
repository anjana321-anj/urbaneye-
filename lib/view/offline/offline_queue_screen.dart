import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';

class OfflineQueueScreen extends StatelessWidget {
  final UserModel user;
  const OfflineQueueScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OfflineViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Offline Reports Queue"),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: vm.loading ? null : () => vm.syncNow(user),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: vm.isOnline ? Colors.green.shade100 : Colors.orange.shade100,
            child: Row(
              children: [
                Icon(vm.isOnline ? Icons.wifi : Icons.wifi_off),
                const SizedBox(width: 8),
                Text(vm.isOnline ? "Status: Online" : "Status: Offline (Queued locally)"),
              ],
            ),
          ),
          Expanded(
            child: vm.loading
                ? const Center(child: CircularProgressIndicator())
                : vm.pendingReports.isEmpty
                    ? const Center(child: Text("No offline reports queued."))
                    : ListView.builder(
                        itemCount: vm.pendingReports.length,
                        itemBuilder: (context, index) {
                          final item = vm.pendingReports[index];
                          return ListTile(
                            title: Text("${item.category} - ${item.subCategory}"),
                            subtitle: Text(item.description),
                            trailing: Text("Ward ${item.ward ?? 'N/A'}"),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

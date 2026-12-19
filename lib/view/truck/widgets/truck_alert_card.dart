import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-27 (citizen side): "Notify me when the garbage truck is near".
/// Turning it on saves the current location as home.
class TruckAlertCard extends StatelessWidget {
  const TruckAlertCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();
    final on = vm.currentUser?.truckAlerts ?? false;

    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.local_shipping_outlined, color: AppColors.success),
        title: const TText("Garbage truck arrival alert"),
        subtitle: const TText(
          "Notify me when the truck is about 1 km or 10 minutes away. Uses this location as your home.",
          style: TextStyle(fontSize: 12.5),
        ),
        value: on,
        onChanged: vm.loading
            ? null
            : (value) async {
                final ok = await vm.setTruckAlerts(value);
                if (!ok) Fluttertoast.showToast(msg: tr(vm.error ?? "Failed"));
              },
      ),
    );
  }
}

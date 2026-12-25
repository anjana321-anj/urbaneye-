import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-29 Missed pickup complaint (citizen)
/// Linked to the ward schedule slot that has passed, sent to the Waste
/// Admin. The citizen is notified when it is rescheduled.
class MissedPickupFormScreen extends StatefulWidget {
  final PassedSlot passed;
  final int ward;

  const MissedPickupFormScreen({super.key, required this.passed, required this.ward});

  @override
  State<MissedPickupFormScreen> createState() => _MissedPickupFormScreenState();
}

class _MissedPickupFormScreenState extends State<MissedPickupFormScreen> {
  final TextEditingController addressController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  @override
  void dispose() {
    addressController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> _submit(MissedPickupViewModel vm) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    if (addressController.text.trim().length < 3) {
      Fluttertoast.showToast(msg: tr("Enter your street or house address"));
      return;
    }
    final ok = await vm.submit(
      citizen: user,
      ward: widget.ward,
      passed: widget.passed,
      address: addressController.text,
      note: noteController.text,
    );
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: ok ? tr("Complaint sent to the Waste Admin") : tr(vm.error ?? "Could not send"),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MissedPickupViewModel>();
    final slot = widget.passed.slot;

    return Scaffold(
      appBar: AppBar(title: const TText("Missed pickup")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.skyLight,
            child: ListTile(
              leading: const Icon(Icons.event_busy, color: AppColors.primary),
              title: Text(
                "${tr(slot.day)}, ${DateFormat('d MMM yyyy').format(widget.passed.date)}",
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text("${tr("Scheduled")}: ${slot.timeSlot} · ${tr("Ward")} ${widget.ward}"),
            ),
          ),
          const SectionTitle("Where should the truck come?"),
          AppTextField(
            controller: addressController,
            label: "Street / house address",
            hint: "e.g. Tole name, house no. 12",
            prefixIcon: Icons.home_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: noteController,
            label: "Note",
            hint: "Optional - anything the team should know",
            maxLines: 3,
            maxLength: 200,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: "Send to Waste Admin",
            icon: Icons.send,
            loading: vm.loading,
            onPressed: () => _submit(vm),
          ),
        ],
      ),
    );
  }
}

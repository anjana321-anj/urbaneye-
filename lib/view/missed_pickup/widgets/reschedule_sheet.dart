import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-29.3: the Waste Admin picks a new pickup date and time; the citizen
/// is notified.
Future<void> showRescheduleSheet(BuildContext context, MissedPickupModel complaint) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => RescheduleSheet(complaint: complaint),
  );
}

class RescheduleSheet extends StatefulWidget {
  final MissedPickupModel complaint;

  const RescheduleSheet({super.key, required this.complaint});

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  final TextEditingController noteController = TextEditingController();
  DateTime? when;

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 14)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (time == null) return;
    setState(() => when = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save(MissedPickupViewModel vm) async {
    if (when == null) {
      Fluttertoast.showToast(msg: tr("Choose the new pickup date and time"));
      return;
    }
    final admin = context.read<UserViewModel>().currentUser!;
    final ok = await vm.reschedule(widget.complaint, when!, noteController.text, admin);
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: ok ? tr("Rescheduled - the citizen was notified") : tr(vm.error ?? "Failed"),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MissedPickupViewModel>();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Reschedule pickup",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.event),
            label: Text(
              when == null
                  ? tr("Choose date and time")
                  : DateFormat('EEE, d MMM yyyy - h:mm a').format(when!),
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: noteController,
            label: "Message to the citizen",
            hint: "Optional",
            maxLength: 150,
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: "Save and notify",
            icon: Icons.notifications_active_outlined,
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}

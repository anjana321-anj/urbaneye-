import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/schedule_model.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/schedule/widgets/slot_editor_card.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-25.2: add, edit or remove collection days for one ward.
class EditWardScheduleScreen extends StatefulWidget {
  final int ward;
  final ScheduleModel? existing;

  const EditWardScheduleScreen({super.key, required this.ward, this.existing});

  @override
  State<EditWardScheduleScreen> createState() => _EditWardScheduleScreenState();
}

class _EditWardScheduleScreenState extends State<EditWardScheduleScreen> {
  late List<ScheduleSlot> slots;

  @override
  void initState() {
    super.initState();
    slots = [
      for (final s in widget.existing?.slots ?? <ScheduleSlot>[])
        ScheduleSlot(day: s.day, startTime: s.startTime, endTime: s.endTime),
    ];
  }

  Future<void> _save(ScheduleViewModel vm) async {
    final admin = context.read<UserViewModel>().currentUser;
    final ok = await vm.saveSchedule(widget.ward, slots, admin?.name ?? "Waste Admin");
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: tr("Schedule saved"));
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not save"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScheduleViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text("${tr("Ward")} ${widget.ward} ${tr("schedule")}")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (int i = 0; i < slots.length; i++)
            SlotEditorCard(
              key: ObjectKey(slots[i]),
              slot: slots[i],
              onChanged: () => setState(() {}),
              onRemove: () => setState(() => slots.removeAt(i)),
            ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => setState(
              () => slots.add(
                ScheduleSlot(day: "Sunday", startTime: "07:00", endTime: "09:00"),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const TText("Add collection day"),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: "Save schedule",
            loading: vm.loading,
            onPressed: () => _save(vm),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_constants.dart';
import '../models/collection_schedule.dart';
import '../providers.dart';
import '../services/services.dart';
import '../widgets/empty_state_widget.dart';

/// US-25: citizen view of the garbage collection days and times of a ward.
/// The ward is detected from GPS when possible and can be changed by hand.
class CollectionScheduleScreen extends ConsumerStatefulWidget {
  const CollectionScheduleScreen({super.key});
  @override
  ConsumerState<CollectionScheduleScreen> createState() => _CollectionScheduleState();
}

class _CollectionScheduleState extends ConsumerState<CollectionScheduleScreen> {
  int? _ward;
  bool _detecting = true, _fromGps = false;

  @override
  void initState() {
    super.initState();
    _detectWard();
  }

  Future<void> _detectWard() async {
    setState(() => _detecting = true);
    int? ward;
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      final ok = await Geolocator.isLocationServiceEnabled() &&
          perm != LocationPermission.denied && perm != LocationPermission.deniedForever;
      if (ok) {
        final p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 10));
        if (LocationService.insideMunicipality(p.latitude, p.longitude)) {
          ward = LocationService.wardFor(p.latitude, p.longitude);
        }
      }
    } catch (_) {/* fall back to manual selection */}
    if (!mounted) return;
    setState(() {
      _detecting = false;
      _fromGps = ward != null;
      _ward = ward ?? _ward;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE').format(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Garbage collection'), actions: [
        IconButton(tooltip: 'Detect my ward', icon: const Icon(Icons.my_location), onPressed: _detecting ? null : _detectWard),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<int>(
          // ignore: deprecated_member_use
          value: _ward,
          decoration: const InputDecoration(labelText: 'Ward', border: OutlineInputBorder()),
          items: [for (final w in AppConstants.wards) DropdownMenuItem(value: w, child: Text('Ward $w'))],
          onChanged: (w) => setState(() { _ward = w; _fromGps = false; }),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 12),
          child: Text(
            _detecting ? 'Detecting your ward from location…' : _fromGps ? 'Ward detected from your location' : 'Choose your ward',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
        if (_ward == null)
          _detecting
              ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              : const Padding(padding: EdgeInsets.only(top: 40), child: EmptyStateWidget('Pick a ward to see its collection days'))
        else
          ref.watch(wardScheduleProvider(_ward!)).when(
                loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text('Could not load the schedule: $e', style: const TextStyle(color: Colors.red)),
                data: (s) => s == null || s.slots.isEmpty
                    ? const Padding(padding: EdgeInsets.only(top: 40), child: EmptyStateWidget('No schedule published for this ward yet'))
                    : _Week(schedule: s, today: today),
              ),
      ]),
    );
  }
}

class _Week extends StatelessWidget {
  final CollectionSchedule schedule;
  final String today;
  const _Week({required this.schedule, required this.today});

  @override
  Widget build(BuildContext context) {
    final green = Colors.green.shade700;
    return Column(children: [
      for (final day in ScheduleSlot.weekDays)
        Builder(builder: (_) {
          final slots = schedule.slotsOn(day);
          final isToday = day == today;
          return Card(
            color: isToday && slots.isNotEmpty ? Colors.green.shade50 : null,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(slots.isEmpty ? Icons.remove_circle_outline : Icons.local_shipping_outlined,
                  color: slots.isEmpty ? Colors.grey : green),
              title: Text(isToday ? '$day (today)' : day,
                  style: TextStyle(fontWeight: isToday ? FontWeight.w800 : FontWeight.w600)),
              trailing: Text(slots.isEmpty ? 'No collection' : slots.map((s) => s.label).join('\n'),
                  textAlign: TextAlign.right,
                  style: TextStyle(color: slots.isEmpty ? Colors.grey : null, fontWeight: FontWeight.w600)),
            ),
          );
        }),
      if (schedule.updatedAt != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('Updated ${DateFormat('d MMM yyyy').format(schedule.updatedAt!)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ),
    ]);
  }
}

/// US-25.2: Waste Management admin adds and edits the schedule of every ward.
class ManageSchedulesScreen extends ConsumerWidget {
  const ManageSchedulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    if (me == null || !(me.isSuper || (me.isAdmin && me.department == 'Waste Management'))) {
      return Scaffold(appBar: AppBar(), body: const EmptyStateWidget('Only the Waste Management admin can edit schedules'));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Collection schedules')),
      body: ref.watch(allSchedulesProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Could not load schedules: $e')),
            data: (byWard) => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: AppConstants.wards.length,
              itemBuilder: (context, i) {
                final ward = AppConstants.wards[i];
                final s = byWard[ward];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('$ward')),
                    title: Text('Ward $ward'),
                    subtitle: Text(s == null || s.slots.isEmpty
                        ? 'No schedule yet'
                        : s.sorted.map((e) => '${e.day.substring(0, 3)} ${e.label}').join(' · ')),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => EditWardScheduleScreen(ward: ward, existing: s))),
                  ),
                );
              },
            ),
          ),
    );
  }
}

class EditWardScheduleScreen extends ConsumerStatefulWidget {
  final int ward;
  final CollectionSchedule? existing;
  const EditWardScheduleScreen({super.key, required this.ward, this.existing});
  @override
  ConsumerState<EditWardScheduleScreen> createState() => _EditWardScheduleState();
}

class _EditWardScheduleState extends ConsumerState<EditWardScheduleScreen> {
  late List<ScheduleSlot> _slots = [...?widget.existing?.sorted];
  bool _saving = false;

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  TimeOfDay _parse(String s) => TimeOfDay(hour: int.parse(s.split(':')[0]), minute: int.parse(s.split(':')[1]));

  Future<void> _pickTime(int i, bool start) async {
    final slot = _slots[i];
    final picked = await showTimePicker(context: context, initialTime: _parse(start ? slot.startTime : slot.endTime));
    if (picked == null) return;
    setState(() => _slots[i] = start ? slot.copyWith(startTime: _fmt(picked)) : slot.copyWith(endTime: _fmt(picked)));
  }

  Future<void> _save() async {
    final me = ref.read(currentUserProvider).value;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(scheduleServiceProvider).save(widget.ward, _slots, updatedBy: me?.name ?? me?.email ?? 'Waste Admin');
      messenger.showSnackBar(SnackBar(content: Text('Ward ${widget.ward} schedule saved')));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ward ${widget.ward} schedule')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (_slots.isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('No collection days yet. Add one below.'))),
        for (var i = 0; i < _slots.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _slots[i].day,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: [for (final d in ScheduleSlot.weekDays) DropdownMenuItem(value: d, child: Text(d))],
                      onChanged: (v) => setState(() => _slots[i] = _slots[i].copyWith(day: v)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => setState(() => _slots.removeAt(i)),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(i, true), icon: const Icon(Icons.schedule), label: Text('From ${_slots[i].startTime}'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(onPressed: () => _pickTime(i, false), icon: const Icon(Icons.schedule), label: Text('To ${_slots[i].endTime}'))),
                ]),
              ]),
            ),
          ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => setState(() => _slots = [..._slots, const ScheduleSlot(day: 'Sunday', startTime: '07:00', endTime: '09:00')]),
          icon: const Icon(Icons.add),
          label: const Text('Add collection day'),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save schedule'),
          ),
        ),
      ]),
    );
  }
}

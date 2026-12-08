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

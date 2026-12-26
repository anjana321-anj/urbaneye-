import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/road_alert_model.dart';
import 'package:urban_eye/view/alerts/widgets/road_alert_card.dart';
import 'package:urban_eye/viewmodel/road_alert_view_model.dart';

/// Citizen view of current and upcoming alerts.
/// The admin screen reuses the list with a delete button.
class RoadAlertsScreen extends StatelessWidget {
  const RoadAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Road closures & repairs')),
      body: const RoadAlertList(),
    );
  }
}

class RoadAlertList extends StatefulWidget {
  final void Function(RoadAlertModel alert)? onDelete;

  const RoadAlertList({super.key, this.onDelete});

  @override
  State<RoadAlertList> createState() => _RoadAlertListState();
}

class _RoadAlertListState extends State<RoadAlertList> {
  late final Stream<List<RoadAlertModel>> _stream =
      context.read<RoadAlertViewModel>().watchAlerts();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RoadAlertModel>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load alerts'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final alerts = snapshot.data!;
        if (alerts.isEmpty) {
          return const Center(child: Text('No road alerts right now'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
          itemCount: alerts.length,
          itemBuilder: (context, i) => RoadAlertCard(
            alert: alerts[i],
            onDelete: widget.onDelete == null
                ? null
                : () => widget.onDelete!(alerts[i]),
          ),
        );
      },
    );
  }
}

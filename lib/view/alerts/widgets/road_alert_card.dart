import 'package:flutter/material.dart';
import 'package:urban_eye/model/road_alert_model.dart';

class RoadAlertCard extends StatelessWidget {
  final RoadAlertModel alert;
  final VoidCallback? onDelete; // only the admin screen passes this

  const RoadAlertCard({super.key, required this.alert, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    final isClosure = alert.type == RoadAlertModel.closure;

    return Card(
      child: ListTile(
        leading: Icon(
          isClosure ? Icons.block : Icons.construction,
          color: isClosure ? Colors.red : Colors.orange,
        ),
        title: Text('${alert.type}: ${alert.roadName}'),
        subtitle: Text(
          'Ward ${alert.ward} - ${alert.isUpcoming ? 'Upcoming' : 'Active'}\n'
          '${format.formatMediumDate(alert.startsAt)} to '
          '${format.formatMediumDate(alert.endsAt)}\n'
          '${alert.description}',
        ),
        trailing: onDelete == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove alert',
                onPressed: onDelete,
              ),
      ),
    );
  }
}

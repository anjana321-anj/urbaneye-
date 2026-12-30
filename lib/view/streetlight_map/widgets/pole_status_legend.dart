import 'package:flutter/material.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_style.dart';

/// US-33.1 legend with the number of poles in each state.
class PoleStatusLegend extends StatelessWidget {
  final List<PoleModel> poles;

  const PoleStatusLegend({super.key, required this.poles});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final status in PoleModel.statuses)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        color: PoleStatusStyle.colorOf(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    TText(PoleModel.statusLabel(status), style: const TextStyle(fontSize: 12)),
                    Text(
                      " (${poles.where((p) => p.status == status).length})",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/offender/plate_history_screen.dart';

/// Sprint 6 - US-19: the Parking Admin types any number plate to see its
/// violations and whether it is a repeat offender.
class PlateSearchScreen extends StatefulWidget {
  const PlateSearchScreen({super.key});

  @override
  State<PlateSearchScreen> createState() => _PlateSearchScreenState();
}

class _PlateSearchScreenState extends State<PlateSearchScreen> {
  final TextEditingController plateController = TextEditingController();

  @override
  void dispose() {
    plateController.dispose();
    super.dispose();
  }

  void _search() {
    final plate = plateController.text.trim();
    if (ReportModel.plateKeyOf(plate).length < 3) {
      Fluttertoast.showToast(msg: tr("Enter a valid number plate"));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PlateHistoryScreen(plateNumber: plate)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      child: Scaffold(
        appBar: AppBar(title: const TText("Search number plate")),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const TText(
              "Spaces and dashes do not matter: BA 2 PA 1234 = BA2PA1234.",
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: plateController,
              label: "Number plate",
              hint: "e.g. BA 2 PA 1234",
              prefixIcon: Icons.directions_car_outlined,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: "Show violations", icon: Icons.search, onPressed: _search),
          ],
        ),
      ),
    );
  }
}

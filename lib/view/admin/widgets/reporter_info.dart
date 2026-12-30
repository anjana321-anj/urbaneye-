import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// US-09.3: admins still see who reported an anonymous report.
/// US-47.3: whistleblower (confidential) reports stay hidden.
class ReporterInfo extends StatefulWidget {
  final ReportModel report;

  const ReporterInfo({super.key, required this.report});

  @override
  State<ReporterInfo> createState() => _ReporterInfoState();
}

class _ReporterInfoState extends State<ReporterInfo> {
  late final Future<Map<String, dynamic>?> _identity;

  @override
  void initState() {
    super.initState();
    _identity = widget.report.isConfidential
        ? Future.value(null)
        : context.read<AdminViewModel>().reporterIdentity(widget.report.id);
  }

  String _label(Map<String, dynamic>? identity) {
    final report = widget.report;
    if (report.isConfidential) return "Confidential whistleblower";
    if (identity == null) return report.publicReporterName;
    final name = identity['name'] ?? '';
    final contact = (identity['contact'] ?? '').toString();
    final anonymous = report.isAnonymous ? " (anonymous to public)" : "";
    return "$name${contact.isNotEmpty ? ' · $contact' : ''}$anonymous";
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _identity,
      builder: (context, snapshot) => ReportInfoSection(
        report: widget.report,
        reporterLabel: _label(snapshot.data),
      ),
    );
  }
}

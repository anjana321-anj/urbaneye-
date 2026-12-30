import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/sla_config.dart';

/// Feature F12 - Admin Panel & Routing
/// US-72 SLA deadlines and auto-escalation
///  1. Super Admin sets the resolution time per category
///  2. reports past the deadline are marked "Overdue" (ReportModel.isOverdue)
///  3. overdue reports are escalated to the Super Admin by email and a
///     dashboard alert (Cloud Function `slaEscalation`)
abstract class SlaRepo {
  Future<SlaConfig> getSla();
  Future<void> saveSla(SlaConfig sla);
  Future<int> applyToOpenReports(SlaConfig sla);
  Future<List<ReportModel>> getOverdueReports();
}

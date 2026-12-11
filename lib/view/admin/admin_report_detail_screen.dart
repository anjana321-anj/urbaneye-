import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/admin/duplicates_screen.dart';
import 'package:urban_eye/view/admin/widgets/assign_worker_sheet.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/common/widgets/status_timeline.dart';
import 'package:urban_eye/view/report/widgets/media_gallery.dart';
import 'package:urban_eye/view/report/widgets/report_info_section.dart';
import 'package:urban_eye/view/super_admin/widgets/reassign_admin_sheet.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Report actions for Department Admins and the Super Admin:
/// verify / reject with reason (US-15), assign field worker (US-22),
/// change status, change severity (US-37), find & merge duplicates (US-55),
/// forward to traffic police (US-21), reassign admin (US-68, Super Admin),
/// see reporter of anonymous reports (US-09), full timeline (US-69).
class AdminReportDetailScreen extends StatefulWidget {
  final String reportId;

  const AdminReportDetailScreen({super.key, required this.reportId});

  @override
  State<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  late final Stream<ReportModel?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReportViewModel>().watchReport(widget.reportId);
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      child: StreamBuilder<ReportModel?>(
        stream: _stream,
        builder: (context, snapshot) {
          final report = snapshot.data;
          if (report == null) {
            return Scaffold(
              appBar: AppBar(),
              body: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : const EmptyState(
                      icon: Icons.search_off, title: "Report not found"),
            );
          }
          return _AdminReportBody(report: report);
        },
      ),
    );
  }
}

class _AdminReportBody extends StatelessWidget {
  final ReportModel report;

  const _AdminReportBody({required this.report});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final actor = context.read<AuthViewModel>().currentUser!;

    // US-02.4: Department Admins only see reports of their own department
    if (actor.isDeptAdmin && actor.department != report.department) {
      return const AccessDeniedScreen();
    }

    final isClosed = [
      ReportStatus.resolved,
      ReportStatus.rejected,
      ReportStatus.withdrawn,
      ReportStatus.merged,
    ].contains(report.status);

    return Scaffold(
      appBar: AppBar(title: Text(report.trackingId)),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MediaGallery(report: report),
              const SizedBox(height: 16),
              _ReporterInfo(report: report),
              const SizedBox(height: 4),
              if (report.assignedAdminName != null)
                Text("Assigned admin: ${report.assignedAdminName}",
                    style: const TextStyle(color: AppColors.textGrey)),
              const SizedBox(height: 16),

              // ---------------- actions ----------------
              if (!isClosed) ...[
                const SectionTitle("Actions"),
                if (report.status == ReportStatus.submitted)
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: "Verify",
                          icon: Icons.verified_outlined,
                          color: AppColors.success,
                          onPressed: () async {
                            final ok = await vm.verify(report, actor);
                            showToast(ok
                                ? "Verified and published to the feed"
                                : vm.error);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PrimaryButton(
                          label: "Reject",
                          icon: Icons.block,
                          color: AppColors.danger,
                          onPressed: () async {
                            final reason = await askRejectReason(context);
                            if (reason == null) return;
                            final ok = await vm.reject(report, reason, actor);
                            showToast(ok ? "Report rejected" : vm.error);
                          },
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: Icons.engineering_outlined,
                  title: report.assignedWorkerName == null
                      ? "Assign field worker"
                      : "Reassign field worker",
                  subtitle: report.assignedWorkerName ?? "Not assigned",
                  onTap: () async {
                    await vm.loadWorkers(report.department);
                    if (!context.mounted) return;
                    final worker = await pickWorker(context, vm.workers);
                    if (worker == null) return;
                    final ok = await vm.assignWorker(report, worker, actor);
                    showToast(ok ? "Assigned to ${worker.name}" : vm.error);
                  },
                ),
                _ActionTile(
                  icon: Icons.sync_alt,
                  title: "Change status",
                  subtitle: ReportStatus.label(report.status),
                  onTap: () => _changeStatus(context, vm, actor),
                ),
                if (report.category == Categories.road)
                  _ActionTile(
                    icon: Icons.speed,
                    title: "Change severity (after inspection)",
                    subtitle: report.severity ?? "Not rated",
                    onTap: () => _changeSeverity(context, vm, actor),
                  ),
                _ActionTile(
                  icon: Icons.merge_type,
                  title: "Find duplicates",
                  subtitle: "Same category within 50 m and 7 days",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DuplicatesScreen(parent: report)),
                  ),
                ),
                // US-21: only on verified parking reports
                if (report.category == Categories.parking &&
                    report.status != ReportStatus.submitted &&
                    report.status != ReportStatus.forwarded)
                  _ActionTile(
                    icon: Icons.local_police_outlined,
                    title: "Forward to Traffic Police",
                    subtitle: "Emails photo, plate, location and time",
                    color: AppColors.info,
                    onTap: () async {
                      final ok = await vm.forwardToTrafficPolice(report, actor);
                      showToast(ok ? "Forwarded to traffic police" : vm.error);
                    },
                  ),
                if (actor.isSuperAdmin)
                  _ActionTile(
                    icon: Icons.swap_horiz,
                    title: "Reassign department admin",
                    subtitle: report.assignedAdminName ?? "Unassigned",
                    onTap: () => showReassignAdminSheet(context, report),
                  ),
              ],
              if (report.forwardedAt != null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Pill("Forwarded to traffic police",
                      color: AppColors.info, icon: Icons.local_police_outlined),
                ),
              const SectionTitle("Status timeline"),
              StatusTimeline(report: report),
              const SizedBox(height: 40),
            ],
          ),
          if (vm.loading)
            Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(
      BuildContext context, AdminViewModel vm, UserModel actor) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ReportStatus.adminSelectable)
              if (s != ReportStatus.rejected)
                ListTile(
                  leading: Icon(Icons.circle, size: 14, color: ReportStatus.color(s)),
                  title: Text(ReportStatus.label(s)),
                  trailing:
                      s == report.status ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(ctx, s),
                ),
          ],
        ),
      ),
    );
    if (status == null || status == report.status) return;
    final ok = await vm.changeStatus(report, status, actor);
    showToast(ok ? "Status updated" : vm.error);
  }

  Future<void> _changeSeverity(
      BuildContext context, AdminViewModel vm, UserModel actor) async {
    final severity = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in Categories.severities)
              ListTile(
                title: Text(s),
                trailing: s == report.severity ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    );
    if (severity == null) return;
    final ok = await vm.changeSeverity(report, severity, actor);
    showToast(ok ? "Severity changed to $severity" : vm.error);
  }
}

/// US-09.3: admins still see the reporter of anonymous reports.
/// US-47.3: whistleblower reports stay hidden even from admins.
class _ReporterInfo extends StatefulWidget {
  final ReportModel report;

  const _ReporterInfo({required this.report});

  @override
  State<_ReporterInfo> createState() => _ReporterInfoState();
}

class _ReporterInfoState extends State<_ReporterInfo> {
  late final Future<Map<String, dynamic>?> _identity;

  @override
  void initState() {
    super.initState();
    _identity = widget.report.isConfidential
        ? Future.value(null)
        : context.read<AdminViewModel>().reporterIdentity(widget.report.id);
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    if (report.isConfidential) {
      return ReportInfoSection(
          report: report, reporterLabel: "Confidential whistleblower");
    }
    return FutureBuilder<Map<String, dynamic>?>(
      future: _identity,
      builder: (context, snap) {
        final identity = snap.data;
        String label = report.publicReporterName;
        if (identity != null) {
          final name = identity['name'] ?? '';
          final phone = identity['phone'] ?? '';
          label = "$name${phone.toString().isNotEmpty ? ' · $phone' : ''}"
              "${report.isAnonymous ? ' (anonymous to public)' : ''}";
        }
        return ReportInfoSection(report: report, reporterLabel: label);
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/models.dart';
import '../../state/admin_controller.dart';
import '../../widgets/ue_widgets.dart';
import '../admin/admin_reports.dart';
import '../admin/admin_shell.dart';

/// Queue for traffic-related reports that need review by Traffic Police.
///
/// Forwarding uses the existing report assignment workflow. The assignment
/// goes to the municipality's road response team, where staff can coordinate
/// onward with Traffic Police.
class ForwardToTrafficPolicePage extends StatefulWidget {
  const ForwardToTrafficPolicePage({super.key});

  @override
  State<ForwardToTrafficPolicePage> createState() =>
      _ForwardToTrafficPolicePageState();
}

class _ForwardToTrafficPolicePageState
    extends State<ForwardToTrafficPolicePage> {
  String _query = '';
  bool _openOnly = true;
  bool _busy = false;

  bool _isTrafficRelated(Report report) =>
      report.category == ReportCategory.road ||
      report.category == ReportCategory.parking ||
      (report.category == ReportCategory.infrastructure &&
          RegExp(r'traffic|signal|crossing|road|vehicle|congestion',
                  caseSensitive: false)
              .hasMatch('${report.title} ${report.description}'));

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminController>();
    final trafficReports = admin.reports.where(_isTrafficRelated).toList()
      ..sort((a, b) {
        final severity = b.severity.index.compareTo(a.severity.index);
        return severity != 0 ? severity : b.createdAt.compareTo(a.createdAt);
      });
    final openCount = trafficReports.where((r) => r.status.isOpen).length;
    final forwardedCount = trafficReports
        .where((r) =>
            r.assignment?.teamId == ReportCategory.road.teamId ||
            r.assignment?.teamId == ReportCategory.parking.teamId)
        .length;
    var visible = trafficReports.where((r) => !_openOnly || r.status.isOpen);
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      visible = visible.where((r) =>
          r.ticket.toLowerCase().contains(q) ||
          r.location.address.toLowerCase().contains(q) ||
          r.location.area.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q));
    }
    final reports = visible.toList();

    return AdminPage(
      title: 'Forward to Traffic Police',
      subtitle: 'Review road, parking and traffic safety reports',
      onRefresh: admin.refresh,
      children: [
        ResponsiveGrid(minItemWidth: 190, children: [
          KpiCard(
              label: 'Traffic related reports',
              value: trafficReports.length,
              icon: Icons.traffic_rounded,
              color: AppColors.electric),
          KpiCard(
              label: 'Open for review',
              value: openCount,
              icon: Icons.pending_actions_rounded,
              color: AppColors.amber),
          KpiCard(
              label: 'Forwarded to response team',
              value: forwardedCount,
              icon: Icons.forward_to_inbox_rounded,
              color: AppColors.emerald),
        ]),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 310,
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search ticket, area or description',
                  ),
                ),
              ),
              FilterChip(
                label: const Text('Open reports only'),
                selected: _openOnly,
                onSelected: (value) => setState(() => _openOnly = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(8),
          child: reports.isEmpty
              ? const SizedBox(
                  height: 220,
                  child: EmptyState(
                    kind: EmptyKind.search,
                    title: 'No traffic reports found',
                    message: 'Try changing the search or open-report filter.',
                  ),
                )
              : AdminTable(
                  columns: const [
                    'Ticket',
                    'Issue',
                    'Area',
                    'Priority',
                    'Status',
                    'Assigned team',
                    'Action'
                  ],
                  flex: const [9, 14, 10, 8, 10, 12, 13],
                  rows: [
                    for (final report in reports) _row(context, admin, report),
                  ],
                ),
        ),
        if (admin.error != null) ...[
          const SizedBox(height: 10),
          Text(admin.error!, style: TextStyle(color: context.ue.error)),
        ],
      ],
    );
  }

  List<Widget> _row(
      BuildContext context, AdminController admin, Report report) {
    final assigned = admin.team(report.assignment?.teamId);
    final isForwarded = report.assignment != null &&
        (report.assignment!.teamId == ReportCategory.road.teamId ||
            report.assignment!.teamId == ReportCategory.parking.teamId);
    final canForward = admin.can(Perm.assignTeam) &&
        report.status.isOpen &&
        !isForwarded &&
        !_busy;
    return [
      Text(report.ticket,
          style: AppText.label(context).copyWith(fontSize: 12.5)),
      Text(report.title,
          style: AppText.caption(context).copyWith(color: context.ue.text),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      Text(report.location.area,
          style: AppText.caption(context).copyWith(color: context.ue.text),
          overflow: TextOverflow.ellipsis),
      SeverityBadge(severity: report.severity),
      StatusBadge(status: report.status, compact: true),
      Text(assigned?.name ?? 'Unassigned',
          style: AppText.caption(context).copyWith(color: context.ue.text),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      Wrap(spacing: 4, children: [
        if (isForwarded)
          const Pill('Forwarded',
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.emerald),
        if (canForward)
          TextButton.icon(
            icon: const Icon(Icons.forward_to_inbox_rounded, size: 17),
            label: const Text('Forward'),
            onPressed: () => _forward(context, admin, report),
          ),
        IconButton(
          tooltip: 'Open report actions',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (sheetContext) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ReportActionsMenu(report: report),
              ),
            ),
          ),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ]),
    ];
  }

  Future<void> _forward(
      BuildContext context, AdminController admin, Report report) async {
    if (report.assignment != null &&
        (report.assignment!.teamId == ReportCategory.road.teamId ||
            report.assignment!.teamId == ReportCategory.parking.teamId)) {
      showToast(context,
          '${report.ticket} is already assigned to a traffic response team.',
          kind: ToastKind.info);
      return;
    }
    final targetTeam = admin.teams
        .where((team) =>
            team.id == report.category.teamId ||
            team.primaryCategory == ReportCategory.road ||
            team.primaryCategory == ReportCategory.parking)
        .toList()
      ..sort((a, b) => a.workload.compareTo(b.workload));
    final team = targetTeam.isEmpty ? null : targetTeam.first;
    if (team == null) {
      showToast(context, 'No road response team is available for assignment.',
          kind: ToastKind.error);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Forward report to Traffic Police?'),
        content: Text(
            'Assign ${report.ticket} to ${team.name} for traffic-police coordination?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Forward report')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    setState(() => _busy = true);
    final error = await admin.assign(report, team.id);
    if (mounted) setState(() => _busy = false);
    if (!context.mounted) return;
    showToast(
      context,
      error ??
          '${report.ticket} forwarded to ${team.name}. Coordinate Traffic Police follow-up through the response team.',
      kind: error == null ? ToastKind.success : ToastKind.error,
    );
  }
}

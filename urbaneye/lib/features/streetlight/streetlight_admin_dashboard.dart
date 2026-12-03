import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/models.dart';
import '../../state/admin_controller.dart';
import '../../widgets/ue_widgets.dart';
import '../admin/admin_dashboard.dart';
import '../admin/admin_reports.dart';
import '../admin/admin_shell.dart';

/// Streetlight maintenance dashboard built from the existing report records.
class StreetlightAdminDashboard extends StatefulWidget {
  const StreetlightAdminDashboard({super.key});

  @override
  State<StreetlightAdminDashboard> createState() =>
      _StreetlightAdminDashboardState();
}

class _StreetlightAdminDashboardState extends State<StreetlightAdminDashboard> {
  bool _openOnly = true;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminController>();
    final all = admin.reports
        .where((r) => r.category == ReportCategory.streetlight)
        .toList()
      ..sort((a, b) {
        final severity = b.severity.index.compareTo(a.severity.index);
        return severity != 0 ? severity : b.createdAt.compareTo(a.createdAt);
      });
    final open = all.where((r) => r.status.isOpen).toList();
    final critical = open
        .where((r) =>
            r.severity == Severity.critical ||
            r.severity == Severity.high ||
            r.escalated ||
            admin.overdue(r))
        .length;
    final resolved = all
        .where((r) =>
            r.status == ReportStatus.resolved ||
            r.status == ReportStatus.closed)
        .length;

    var filtered = all.where((r) => !_openOnly || r.status.isOpen);
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered.where((r) =>
          r.ticket.toLowerCase().contains(q) ||
          r.location.area.toLowerCase().contains(q) ||
          r.location.address.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q));
    }
    final reports = filtered.toList();

    return AdminPage(
      title: 'Streetlight Admin Dashboard',
      subtitle: 'Streetlight faults, response teams and maintenance status',
      onRefresh: admin.refresh,
      actions: [
        UeButton(
          label: 'All streetlight reports',
          icon: Icons.inbox_rounded,
          variant: ButtonVariant.outline,
          expand: false,
          height: 44,
          onPressed: () => context
              .read<AdminNav>()
              .go('reports', cat: ReportCategory.streetlight),
        ),
      ],
      children: [
        ResponsiveGrid(minItemWidth: 190, children: [
          KpiCard(
              label: 'Total streetlight reports',
              value: all.length,
              icon: Icons.lightbulb_outline_rounded,
              color: AppColors.amber),
          KpiCard(
              label: 'Open work orders',
              value: open.length,
              icon: Icons.pending_actions_rounded,
              color: AppColors.electric),
          KpiCard(
              label: 'High priority / overdue',
              value: critical,
              icon: Icons.warning_amber_rounded,
              color: AppColors.red),
          KpiCard(
              label: 'Resolved',
              value: resolved,
              icon: Icons.task_alt_rounded,
              color: AppColors.emerald),
        ]),
        const SizedBox(height: 14),
        PanelCard(
          title: 'Streetlight fault locations',
          subtitle:
              '${open.length} open faults across ${open.map((r) => r.location.area).toSet().length} areas',
          child: SizedBox(
            height: 340,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: AdminCityMap(reports: open),
            ),
          ),
        ),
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
                    hintText: 'Search ticket, area or fault',
                  ),
                ),
              ),
              FilterChip(
                label: const Text('Open work orders only'),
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
                    title: 'No streetlight work orders found',
                    message:
                        'Try changing the search or open-work-order filter.',
                  ),
                )
              : AdminTable(
                  columns: const [
                    'Ticket',
                    'Fault',
                    'Area',
                    'Team',
                    'Priority',
                    'Status',
                    'SLA',
                    'Actions'
                  ],
                  flex: const [9, 13, 10, 12, 8, 10, 10, 9],
                  rows: [
                    for (final report in reports) _row(context, admin, report)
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
    final team = admin.team(report.assignment?.teamId);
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
      Text(team?.name ?? 'Unassigned',
          style: AppText.caption(context).copyWith(color: context.ue.text),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      SeverityBadge(severity: report.severity),
      StatusBadge(status: report.status, compact: true),
      report.status.isOpen
          ? SlaChip(remaining: admin.remaining(report))
          : Text('—', style: AppText.caption(context)),
      Wrap(spacing: 2, children: [
        if (admin.can(Perm.assignTeam) && report.status.isOpen)
          IconButton(
            tooltip: 'Assign to a maintenance team',
            icon: const Icon(Icons.groups_2_outlined),
            onPressed: () => runAdminAction(context, 'assign', report),
          ),
        if (admin.can(Perm.updateStatus) &&
            report.status.nextAllowed.isNotEmpty)
          IconButton(
            tooltip: 'Update work order status',
            icon: const Icon(Icons.sync_alt_rounded),
            onPressed: () => runAdminAction(context, 'status', report),
          ),
      ]),
    ];
  }
}

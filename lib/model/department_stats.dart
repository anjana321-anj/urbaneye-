/// US-70: numbers of one department for the Super Admin comparison.
class DepartmentStats {
  final String department;
  final int total;
  final int pending;
  final int resolved;
  final int overdue;
  final Duration? averageResolution;

  const DepartmentStats({
    required this.department,
    required this.total,
    required this.pending,
    required this.resolved,
    required this.overdue,
    required this.averageResolution,
  });

  double get resolvedPercent => total == 0 ? 0 : resolved / total;
}

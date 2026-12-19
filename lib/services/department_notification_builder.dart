/// US-16: Constructs localized alert messages for auto-forwarded waste reports.
class DepartmentNotificationBuilder {
  static String buildTitle(String category, int ward) {
    return 'New $category Report in Ward $ward';
  }

  static String buildBody({
    required String title,
    required bool isHazardous,
    required String address,
  }) {
    final flag = isHazardous ? '[HAZARDOUS] ' : '';
    return '$flag$title reported at $address. Requires immediate dispatch.';
  }
}

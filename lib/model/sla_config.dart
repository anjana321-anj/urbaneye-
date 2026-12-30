import 'package:urban_eye/constants/report_categories.dart';

/// US-72 SLA deadlines: hours to resolve a report, per category, with
/// tighter limits for some sub-categories (e.g. open manhole 24 hours).
/// Stored in settings/sla and set by the Super Admin.
class SlaConfig {
  Map<String, int> categoryHours; // category key -> hours
  Map<String, int> subCategoryHours; // sub-category -> hours (overrides)

  SlaConfig({required this.categoryHours, required this.subCategoryHours});

  static SlaConfig defaults() => SlaConfig(
        categoryHours: {
          Categories.parking: 24,
          Categories.waste: 48,
          Categories.streetLight: 72,
          Categories.road: 168,
          Categories.water: 72,
          Categories.construction: 168,
        },
        subCategoryHours: {
          "Open manhole": 24,
          "Contaminated water": 24,
          "Exposed wire": 24,
        },
      );

  /// Hours allowed for a report (sub-category limit wins).
  int hoursFor(String category, String subCategory) {
    return subCategoryHours[subCategory] ??
        categoryHours[category] ??
        defaults().categoryHours[category] ??
        168;
  }

  DateTime dueFrom(DateTime createdAt, String category, String subCategory) =>
      createdAt.add(Duration(hours: hoursFor(category, subCategory)));

  Map<String, dynamic> toMap() => {
        'categoryHours': categoryHours,
        'subCategoryHours': subCategoryHours,
      };

  factory SlaConfig.fromMap(Map<String, dynamic>? map) {
    final d = defaults();
    if (map == null) return d;
    Map<String, int> ints(dynamic v, Map<String, int> fallback) {
      if (v is! Map) return fallback;
      return v.map((k, value) => MapEntry(k.toString(), (value as num).toInt()));
    }

    return SlaConfig(
      categoryHours: {...d.categoryHours, ...ints(map['categoryHours'], {})},
      subCategoryHours: ints(map['subCategoryHours'], d.subCategoryHours),
    );
  }
}

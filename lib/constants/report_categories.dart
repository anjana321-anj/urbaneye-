import 'package:flutter/material.dart';

/// US-08: six categories, each with its own sub-categories.
/// One category = one department, so category key is also the department key.
class ReportCategory {
  final String key;
  final String name;
  final String code; // used in tracking ID: UE-<CODE>-<YEAR>-<NUMBER> (US-11)
  final String adminTitle;
  final IconData icon;
  final Color color;
  final List<String> subCategories;

  const ReportCategory({
    required this.key,
    required this.name,
    required this.code,
    required this.adminTitle,
    required this.icon,
    required this.color,
    required this.subCategories,
  });
}

class Categories {
  static const String parking = "illegal_parking";
  static const String waste = "waste";
  static const String streetLight = "street_light";
  static const String road = "road";
  static const String water = "water_drainage";
  static const String construction = "illegal_construction";

  static const List<ReportCategory> all = [
    ReportCategory(
      key: parking,
      name: "Illegal Parking",
      code: "PRK",
      adminTitle: "Parking Admin",
      icon: Icons.local_parking,
      color: Color(0xFF2563EB),
      subCategories: [
        "Car",
        "Motorbike",
        "Bus / Truck",
        "Other vehicle",
      ],
    ),
    // US-23
    ReportCategory(
      key: waste,
      name: "Waste",
      code: "WST",
      adminTitle: "Waste Admin",
      icon: Icons.delete_outline,
      color: Color(0xFF16A34A),
      subCategories: [
        "Garbage pile",
        "Overflowing bin",
        "Burning waste",
        "Dead animal",
      ],
    ),
    // US-31
    ReportCategory(
      key: streetLight,
      name: "Street Light",
      code: "SLT",
      adminTitle: "Streetlight Admin",
      icon: Icons.lightbulb_outline,
      color: Color(0xFFF59E0B),
      subCategories: [
        "Not working",
        "Flickering",
        "On during day",
        "Damaged pole",
        "Exposed wire",
      ],
    ),
    // US-36
    ReportCategory(
      key: road,
      name: "Road",
      code: "ROD",
      adminTitle: "Road Admin",
      icon: Icons.add_road,
      color: Color(0xFF6B7280),
      subCategories: [
        "Pothole",
        "Crack",
        "Broken road",
        "Missing road sign",
        "Blocked road",
      ],
    ),
    // US-42 + US-43
    ReportCategory(
      key: water,
      name: "Water & Drainage",
      code: "WTR",
      adminTitle: "Water & Drainage Admin",
      icon: Icons.water_drop_outlined,
      color: Color(0xFF0891B2),
      subCategories: [
        "Pipe leak",
        "No supply",
        "Low pressure",
        "Contaminated water",
        "Blocked drain",
        "Overflowing drain",
        "Open manhole",
        "Broken cover",
      ],
    ),
    // US-48
    ReportCategory(
      key: construction,
      name: "Illegal Construction",
      code: "CON",
      adminTitle: "Construction Admin",
      icon: Icons.construction,
      color: Color(0xFF7C3AED),
      subCategories: [
        "Footpath encroachment",
        "Public land encroachment",
        "River bank encroachment",
        "Road extension encroachment",
      ],
    ),
  ];

  static ReportCategory byKey(String key) {
    return all.firstWhere((c) => c.key == key, orElse: () => all.first);
  }

  // ---------- Category specific options ----------

  // US-17 parking violation types
  static const List<String> violationTypes = [
    "Footpath parking",
    "No-parking zone",
    "Double parking",
    "Blocking gate/driveway",
    "Other",
  ];

  // US-24 waste types (multi select)
  static const String hazardousWaste = "Hazardous/Medical";
  static const List<String> wasteTypes = [
    "Organic",
    "Plastic",
    hazardousWaste,
    "Construction debris",
    "Mixed",
  ];

  // US-37 severity
  static const String severityMinor = "Minor";
  static const String severityMajor = "Major";
  static const String severityDangerous = "Dangerous";
  static const List<String> severities = [
    severityMinor,
    severityMajor,
    severityDangerous,
  ];

  /// Sub-categories that make a report urgent automatically.
  /// US-31 exposed wire, US-42 contaminated water, US-43 open manhole.
  static const List<String> urgentSubCategories = [
    "Exposed wire",
    "Contaminated water",
    "Open manhole",
  ];

  /// US-24: hazardous waste is high priority.
  static bool isUrgent({
    required String subCategory,
    List<String> wasteTypes = const [],
  }) {
    return urgentSubCategories.contains(subCategory) ||
        wasteTypes.contains(hazardousWaste);
  }
}

import 'package:flutter/material.dart';

/// US-21 & US-22: Waste and municipal issue categories.
class ReportCategoryInfo {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final String department;
  final List<String> subcategories;

  const ReportCategoryInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.department,
    required this.subcategories,
  });
}

class ReportCategories {
  static const String garbagePile = "garbage_pile";
  static const String overflowingBin = "overflowing_bin";
  static const String uncollectedWaste = "uncollected_waste";
  static const String illegalDumping = "illegal_dumping";

  static const Map<String, ReportCategoryInfo> wasteCategories = {
    garbagePile: ReportCategoryInfo(
      id: garbagePile,
      title: "Garbage Pile",
      description: "Uncollected trash accumulation in public space or roadside",
      icon: Icons.delete_outline,
      department: "Waste Management",
      subcategories: ["Roadside pile", "Park/Public area", "Drain blockage trash"],
    ),
    overflowingBin: ReportCategoryInfo(
      id: overflowingBin,
      title: "Overflowing Bin",
      description: "Public trash container or waste bin overflowing",
      icon: Icons.delete_forever_outlined,
      department: "Waste Management",
      subcategories: ["Public waste bin", "Market collection container", "Residential bin"],
    ),
  };
}

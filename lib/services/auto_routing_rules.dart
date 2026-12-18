import 'package:urban_eye/constants/app_constants.dart';

/// US-16: Dispatch rules engine matching ward numbers and waste types to departments.
class AutoRoutingRules {
  /// Resolves the default target department based on category ID and ward number.
  static String getTargetDepartment({
    required String categoryId,
    required int wardNumber,
  }) {
    final cat = categoryId.toLowerCase();
    if (cat.contains('garbage') || cat.contains('overflow') || cat.contains('waste')) {
      return Departments.wasteManagement;
    }
    if (cat.contains('pothole') || cat.contains('road') || cat.contains('bridge')) {
      return Departments.roadInfrastructure;
    }
    if (cat.contains('water') || cat.contains('pipe') || cat.contains('sewage')) {
      return Departments.waterSupply;
    }
    return Departments.wasteManagement;
  }

  /// Determines priority score (1-5) based on severity flags.
  static int calculatePriorityScore({
    required String categoryId,
    required bool isHazardous,
    required int upvoteCount,
  }) {
    int score = 2; // Default Medium
    if (isHazardous) score += 2;
    if (upvoteCount >= 10) score += 1;
    return score.clamp(1, 5);
  }
}

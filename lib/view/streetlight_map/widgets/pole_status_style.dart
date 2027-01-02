import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/pole_model.dart';

/// US-33.1: working = green, faulty = yellow, under repair = orange.
class PoleStatusStyle {
  static const Color orange = Color(0xFFEA580C);
  static const Color yellow = Color(0xFFEAB308);

  static Color colorOf(String status) {
    switch (status) {
      case PoleModel.faulty:
        return yellow;
      case PoleModel.underRepair:
        return orange;
      default:
        return AppColors.success;
    }
  }

  static IconData iconOf(String status) {
    switch (status) {
      case PoleModel.faulty:
        return Icons.lightbulb_outline;
      case PoleModel.underRepair:
        return Icons.build_circle_outlined;
      default:
        return Icons.lightbulb;
    }
  }
}

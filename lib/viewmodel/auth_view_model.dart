import 'package:flutter/material.dart';

/// AuthViewModel for mobile validation and authentication state.
class AuthViewModel extends ChangeNotifier {
  static bool isValidNepaliMobile(String digits) {
    return RegExp(r'^9[78]\d{8}$').hasMatch(digits.trim());
  }
}

import 'package:flutter/material.dart';

/// Lets services (push notifications) open screens without a BuildContext.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

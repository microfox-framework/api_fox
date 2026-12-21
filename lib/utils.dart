import 'package:flutter/widgets.dart';

final navigatorKey = GlobalKey<NavigatorState>();

extension StringExtensions on String {
  bool equalIgnoreCase(String value) => toLowerCase().contains(value.toLowerCase());
}
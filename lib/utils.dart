import 'package:flutter/widgets.dart';

final navigatorKey = GlobalKey<NavigatorState>();

extension StringExtensions on String {
  bool equalIgnoreCase(String value) =>
      toLowerCase().contains(value.toLowerCase());
}

dynamic resolveJsonPointer(Map<String, dynamic> document, String ref) {
  if (!ref.startsWith('#/')) {
    throw UnsupportedError('External references are not supported');
  }

  final pointer = Uri.decodeComponent(ref.substring(2));

  final segments = pointer
      .split('/')
      .map((segment) => segment.replaceAll('~1', '/').replaceAll('~0', '~'))
      .toList();

  dynamic current = document;

  for (final segment in segments) {
    if (current is Map<String, dynamic>) {
      current = current[segment];
    } else if (current is List) {
      current = current[int.parse(segment)];
    } else {
      return null;
    }

    if (current == null) return null;
  }

  return current;
}

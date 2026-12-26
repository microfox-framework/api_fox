import 'package:api_fox/utils.dart';

enum ParameterLocation {
  path,
  query,
  header,
  body,
  cookie;

  static ParameterLocation getValue(String str) {
    return ParameterLocation.values.singleWhere(
      (element) => element.name.equalIgnoreCase(str),
    );
  }
}

class Parameter {
  final String name;
  final ParameterLocation? location; // in: path, query, header, body, cookie
  final bool required;
  final String type;
  final String? description;
  final String? example;

  Parameter({
    required this.name,
    required this.location,
    required this.required,
    required this.type,
    required this.description,
    this.example,
  });

  factory Parameter.fromMap(Map<String, dynamic> map) {
    var name = map['name']?.toString() ?? '';
    var location = map['in'] == null
        ? null
        : ParameterLocation.getValue(map['in']);
    var required = map['required'] ?? false;
    var schema = map['schema'] as Map<String, dynamic>?;
    var type = schema?['type']?.toString() ?? map['type']?.toString() ?? 'string';
    var description = map['description']?.toString();

    // Extract example from OpenAPI: parameter.example, schema.example, schema.examples, schema.default
    String? example;
    if (map['example'] != null) {
      example = _stringifyExample(map['example']);
    } else if (map['examples'] is Map && (map['examples'] as Map).isNotEmpty) {
      final first = (map['examples'] as Map).values.first;
      if (first is Map && first['value'] != null) {
        example = _stringifyExample(first['value']);
      }
    } else if (schema != null) {
      if (schema['example'] != null) {
        example = _stringifyExample(schema['example']);
      } else if (schema['default'] != null) {
        example = _stringifyExample(schema['default']);
      } else if (schema['enum'] is List && (schema['enum'] as List).isNotEmpty) {
        example = _stringifyExample((schema['enum'] as List).first);
      }
    }

    return Parameter(
      name: name,
      location: location,
      required: required,
      type: type,
      description: description,
      example: example,
    );
  }

  static String _stringifyExample(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    if (value is List) return value.map((e) => e.toString()).join(',');
    return value.toString();
  }
}

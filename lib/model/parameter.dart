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

  Parameter({
    required this.name,
    required this.location,
    required this.required,
    required this.type,
    required this.description,
  });

  factory Parameter.fromMap(Map<String, dynamic> map) {
    var name = map['name']?.toString() ?? '';
    var location = map['in'] == null
        ? null
        : ParameterLocation.getValue(map['in']);
    var required = map['required'] ?? false;
    var type = map['schema']['type'];
    var description = map['description'];
    return Parameter(
      name: name,
      location: location,
      required: required,
      type: type,
      description: description,
    );
  }
}

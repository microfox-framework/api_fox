class Parameter {
  final String name;
  final String location; // in: path, query, header, body, cookie
  final bool required;
  final String? schemaType;
  final dynamic example;

  Parameter({required this.name, required this.location, required this.required, this.schemaType, this.example});

  factory Parameter.fromMap(Map<String, dynamic> m) {
    final schema = m['schema'] as Map<String, dynamic>?;
    String? t;
    if (schema != null) t = schema['type']?.toString();
    // some swagger variants put type at top-level
    t ??= m['type']?.toString();
    return Parameter(
      name: m['name']?.toString() ?? '',
      location: m['in']?.toString() ?? 'query',
      required: (m['required'] == true),
      schemaType: t,
      example: m['example'],
    );
  }
}

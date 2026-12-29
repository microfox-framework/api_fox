import 'dart:convert';

class RequestBody {
  final Map<String, dynamic>? content;
  /// mediaType -> example string (already formatted)
  final Map<String, String> examples;
  /// mediaType -> list of form fields for application/x-www-form-urlencoded
  final Map<String, List<MapEntry<String, String>>> formExamples;
  /// Generated object example (from schema) used as fallback for any media type
  final Map<String, dynamic>? objectExample;

  RequestBody({
    this.content,
    this.examples = const {},
    this.formExamples = const {},
    this.objectExample,
  });

  factory RequestBody.fromMap(
    Map<String, dynamic> m, {
    Map<String, dynamic>? document,
  }) {
    final content = m['content'] as Map<String, dynamic>?;
    final examples = <String, String>{};
    final formExamples = <String, List<MapEntry<String, String>>>{};
    Map<String, dynamic>? objectExample;

    if (content != null) {
      content.forEach((mediaType, mediaObj) {
        if (mediaObj is! Map<String, dynamic>) return;

        dynamic exampleValue;
        Map<String, dynamic>? schema;

        // 1. content[mediaType].example
        if (mediaObj['example'] != null) {
          exampleValue = mediaObj['example'];
        }
        // 2. content[mediaType].examples.{name}.value
        else if (mediaObj['examples'] is Map &&
            (mediaObj['examples'] as Map).isNotEmpty) {
          final first = (mediaObj['examples'] as Map).values.first;
          if (first is Map && first['value'] != null) {
            exampleValue = first['value'];
          }
        }
        // 3. schema.example / generate from schema
        if (mediaObj['schema'] is Map) {
          schema = _resolveSchema(
            mediaObj['schema'] as Map<String, dynamic>,
            document,
          );
          if (exampleValue == null) {
            if (schema['example'] != null) {
              exampleValue = schema['example'];
            } else if (schema['default'] != null) {
              exampleValue = schema['default'];
            } else {
              exampleValue = _generateFromSchema(schema, document);
            }
          }
        }

        // Keep first object-shaped example as shared fallback
        if (objectExample == null && exampleValue is Map) {
          objectExample = Map<String, dynamic>.from(
            exampleValue.map((k, v) => MapEntry(k.toString(), v)),
          );
        } else if (objectExample == null &&
            schema != null &&
            schema['properties'] is Map) {
          final generated = _generateFromSchema(schema, document);
          if (generated is Map) {
            objectExample = Map<String, dynamic>.from(
              generated.map((k, v) => MapEntry(k.toString(), v)),
            );
          }
        }

        // JSON
        if (mediaType.contains('json')) {
          if (exampleValue != null) {
            if (exampleValue is String) {
              examples[mediaType] = exampleValue;
            } else {
              try {
                examples[mediaType] =
                    const JsonEncoder.withIndent('  ').convert(exampleValue);
              } catch (_) {
                examples[mediaType] = exampleValue.toString();
              }
            }
          }
        }

        // XML – store string example, or convert object → XML
        if (mediaType.contains('xml')) {
          if (exampleValue is String && exampleValue.trim().startsWith('<')) {
            examples[mediaType] = exampleValue;
          } else if (exampleValue is Map) {
            examples[mediaType] = _objectToXml(exampleValue);
          } else if (exampleValue != null) {
            examples[mediaType] = exampleValue.toString();
          }
        }

        // form-urlencoded / multipart
        if (mediaType.contains('x-www-form-urlencoded') ||
            mediaType.contains('multipart') ||
            mediaType.contains('form')) {
          final fields = <MapEntry<String, String>>[];
          if (exampleValue is Map) {
            exampleValue.forEach((k, v) {
              fields.add(MapEntry(k.toString(), _stringify(v)));
            });
          } else if (schema != null) {
            final props = schema['properties'] as Map<String, dynamic>?;
            if (props != null) {
              props.forEach((k, v) {
                if (v is Map) {
                  final ex = v['example'] ?? v['default'];
                  fields.add(MapEntry(k, _stringify(ex ?? '')));
                } else {
                  fields.add(MapEntry(k, ''));
                }
              });
            }
          }
          if (fields.isNotEmpty) {
            formExamples[mediaType] = fields;
          }
        }

        // text/plain and other text/*
        if (mediaType.startsWith('text/') && !mediaType.contains('xml')) {
          if (exampleValue != null) {
            examples[mediaType] = exampleValue is String
                ? exampleValue
                : exampleValue.toString();
          }
        }
      });
    }

    // Fallbacks when OpenAPI only defines application/json
    if (objectExample != null) {
      // JSON fallback key
      if (!examples.keys.any((k) => k.contains('json'))) {
        try {
          examples['application/json'] =
              const JsonEncoder.withIndent('  ').convert(objectExample);
        } catch (_) {}
      }
      // XML fallback
      if (!examples.keys.any((k) => k.contains('xml'))) {
        examples['application/xml'] = _objectToXml(objectExample!);
      }
      // Form fallback
      if (formExamples.isEmpty) {
        final fields = <MapEntry<String, String>>[];
        objectExample!.forEach((k, v) {
          fields.add(MapEntry(k, _stringify(v)));
        });
        if (fields.isNotEmpty) {
          formExamples['application/x-www-form-urlencoded'] = fields;
        }
      }
    }

    return RequestBody(
      content: content,
      examples: examples,
      formExamples: formExamples,
      objectExample: objectExample,
    );
  }

  static String _stringify(dynamic v) {
    if (v == null) return '';
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();
    if (v is List) return v.map(_stringify).join(',');
    if (v is Map) {
      try {
        return jsonEncode(v);
      } catch (_) {
        return v.toString();
      }
    }
    return v.toString();
  }

  /// Convert a Map/List structure to a simple XML string
  static String _objectToXml(dynamic value, {String rootName = 'root'}) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    _writeXmlNode(buffer, rootName, value, 0);
    return buffer.toString().trimRight();
  }

  static void _writeXmlNode(
    StringBuffer buffer,
    String name,
    dynamic value,
    int indent,
  ) {
    final pad = '  ' * indent;
    if (value == null) {
      buffer.writeln('$pad<$name/>');
      return;
    }
    if (value is Map) {
      buffer.writeln('$pad<$name>');
      value.forEach((k, v) {
        _writeXmlNode(buffer, k.toString(), v, indent + 1);
      });
      buffer.writeln('$pad</$name>');
    } else if (value is List) {
      for (final item in value) {
        _writeXmlNode(buffer, name, item, indent);
      }
    } else {
      final text = value
          .toString()
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;')
          .replaceAll('"', '&quot;');
      buffer.writeln('$pad<$name>$text</$name>');
    }
  }

  static Map<String, dynamic> _resolveSchema(
    Map<String, dynamic> schema,
    Map<String, dynamic>? document,
  ) {
    if (schema['\$ref'] is String && document != null) {
      final resolved = resolveJsonPointer(document, schema['\$ref'] as String);
      if (resolved is Map<String, dynamic>) {
        // Merge allOf if present on resolved
        return _flattenAllOf(resolved, document);
      }
    }
    return _flattenAllOf(schema, document);
  }

  /// Merge allOf subschemas into one flat schema for example generation
  static Map<String, dynamic> _flattenAllOf(
    Map<String, dynamic> schema,
    Map<String, dynamic>? document, {
    int depth = 0,
  }) {
    if (depth > 8) return schema;
    if (schema['allOf'] is! List) return schema;

    final merged = <String, dynamic>{
      'type': 'object',
      'properties': <String, dynamic>{},
      'required': <dynamic>[],
    };
    for (final item in schema['allOf'] as List) {
      if (item is! Map<String, dynamic>) continue;
      var sub = item;
      if (sub['\$ref'] is String && document != null) {
        final resolved =
            resolveJsonPointer(document, sub['\$ref'] as String);
        if (resolved is Map<String, dynamic>) sub = resolved;
      }
      sub = _flattenAllOf(sub, document, depth: depth + 1);

      if (sub['properties'] is Map) {
        (merged['properties'] as Map).addAll(sub['properties'] as Map);
      }
      if (sub['required'] is List) {
        (merged['required'] as List).addAll(sub['required'] as List);
      }
      if (sub['example'] != null && merged['example'] == null) {
        merged['example'] = sub['example'];
      }
      // Copy other useful keys
      for (final key in ['type', 'default', 'enum', 'format']) {
        if (sub[key] != null && merged[key] == null) {
          merged[key] = sub[key];
        }
      }
    }
    // Preserve top-level example on the allOf schema itself
    if (schema['example'] != null) merged['example'] = schema['example'];
    return merged;
  }

  static dynamic _generateFromSchema(
    Map<String, dynamic> schema,
    Map<String, dynamic>? document, {
    int depth = 0,
  }) {
    if (depth > 6) return null;
    schema = _resolveSchema(schema, document);

    // oneOf / anyOf → take first branch
    for (final key in ['oneOf', 'anyOf']) {
      if (schema[key] is List && (schema[key] as List).isNotEmpty) {
        final first = (schema[key] as List).first;
        if (first is Map<String, dynamic>) {
          return _generateFromSchema(first, document, depth: depth + 1);
        }
      }
    }

    if (schema['example'] != null) return schema['example'];
    if (schema['default'] != null) return schema['default'];
    if (schema['enum'] is List && (schema['enum'] as List).isNotEmpty) {
      return (schema['enum'] as List).first;
    }

    final type = schema['type']?.toString();
    switch (type) {
      case 'object':
        final props = schema['properties'] as Map<String, dynamic>?;
        if (props == null || props.isEmpty) return <String, dynamic>{};
        final result = <String, dynamic>{};
        props.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            final val = _generateFromSchema(v, document, depth: depth + 1);
            if (val != null) result[k] = val;
          }
        });
        return result;
      case 'array':
        final items = schema['items'];
        if (items is Map<String, dynamic>) {
          final item = _generateFromSchema(items, document, depth: depth + 1);
          return item != null ? [item] : [];
        }
        return [];
      case 'integer':
      case 'number':
        return 0;
      case 'boolean':
        return false;
      case 'string':
        final format = schema['format']?.toString();
        if (format == 'date') return '2024-01-01';
        if (format == 'date-time') return '2024-01-01T00:00:00Z';
        if (format == 'email') return 'user@example.com';
        if (format == 'uuid') return '00000000-0000-0000-0000-000000000000';
        if (format == 'uri' || format == 'url') return 'https://example.com';
        return 'string';
      default:
        // No type but has properties → treat as object
        if (schema['properties'] is Map) {
          return _generateFromSchema(
            {...schema, 'type': 'object'},
            document,
            depth: depth,
          );
        }
        return null;
    }
  }
}

dynamic resolveJsonPointer(Map<String, dynamic> document, String ref) {
  if (!ref.startsWith('#/')) return null;
  final pointer = Uri.decodeComponent(ref.substring(2));
  final segments = pointer
      .split('/')
      .map((s) => s.replaceAll('~1', '/').replaceAll('~0', '~'))
      .toList();
  dynamic current = document;
  for (final segment in segments) {
    if (current is Map<String, dynamic>) {
      current = current[segment];
    } else if (current is List) {
      current = current[int.tryParse(segment) ?? 0];
    } else {
      return null;
    }
    if (current == null) return null;
  }
  return current;
}

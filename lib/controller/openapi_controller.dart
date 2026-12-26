import 'dart:convert';
import 'dart:developer' as developer;

import 'package:api_fox/model/api_info.dart';
import 'package:api_fox/model/auth_config.dart';
import 'package:api_fox/model/auth_type.dart';
import 'package:api_fox/model/body_content_type.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/form_field_item.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:api_fox/model/request_body.dart';
import 'package:api_fox/model/response_meta.dart';
import 'package:api_fox/model/tag_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:get/get.dart';
import 'package:highlight/highlight.dart';
import 'package:highlight/languages/json.dart';
import 'package:highlight/languages/xml.dart';
import 'package:http/http.dart' as http;

class OpenApiController extends GetxController {
  final reqBody = CodeController(language: json);
  final respBody = CodeController(language: json);

  var endpoints = <Endpoint>[].obs;
  var tags = <TagInfo>[].obs;
  var apiInfo = Rxn<ApiInfo>();
  var selectedEndpoint = Rxn<Endpoint>();
  var selectedTag = Rxn<TagInfo>();

  /// Raw OpenAPI document for $ref resolution and examples
  Map<String, dynamic>? openApiDoc;

  // Base URL / target server
  final baseUrlController =
      TextEditingController(text: 'http://127.0.0.1:9090');
  var servers = <String>[].obs;
  var selectedServer = ''.obs;

  // Content type
  var bodyContentType = BodyContentType.json.obs;

  // Form-urlencoded fields
  var formFields = <FormFieldItem>[].obs;

  // Auth
  final auth = AuthConfig();

  // Response meta
  final responseMeta = ResponseMeta();

  // Parameter value controllers (keyed by param name)
  final Map<String, TextEditingController> paramControllers = {};

  TextEditingController getParamController(String name, {String example = ''}) {
    if (!paramControllers.containsKey(name)) {
      paramControllers[name] = TextEditingController(text: example);
    }
    return paramControllers[name]!;
  }

  @override
  void onInit() {
    super.onInit();
    formFields.add(FormFieldItem());
  }

  @override
  void onClose() {
    for (var f in formFields) {
      f.dispose();
    }
    auth.dispose();
    baseUrlController.dispose();
    for (var c in paramControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  void addFormField() {
    formFields.add(FormFieldItem());
  }

  void removeFormField(int index) {
    if (formFields.length > 1) {
      formFields[index].dispose();
      formFields.removeAt(index);
    }
  }

  /// Force CodeController text update + UI rebuild
  void _setReqBodyText(String text, {required Mode language}) {
    reqBody.language = language;
    // Clear first so the editor does not keep previous content
    reqBody.text = '';
    reqBody.text = text;
  }

  void setBodyContentType(BodyContentType type) {
    bodyContentType.value = type;
    final ep = selectedEndpoint.value;
    if (ep != null) {
      fillRequestBodyExample(ep);
    } else {
      if (type == BodyContentType.json) {
        _setReqBodyText('{}', language: json);
      } else if (type == BodyContentType.xml) {
        _setReqBodyText(
          '<?xml version="1.0" encoding="UTF-8"?>\n<root/>',
          language: xml,
        );
      }
    }
  }

  void prettyFormatRequestBody() {
    final text = reqBody.text;
    if (text.trim().isEmpty) return;
    try {
      if (bodyContentType.value == BodyContentType.json) {
        final decoded = jsonDecode(text);
        _setReqBodyText(
          const JsonEncoder.withIndent('  ').convert(decoded),
          language: json,
        );
      } else if (bodyContentType.value == BodyContentType.xml) {
        final pretty = _prettyXml(text);
        if (pretty.isNotEmpty) {
          _setReqBodyText(pretty, language: xml);
        }
      }
    } catch (_) {}
  }

  void prettyFormatResponseBody() {
    final text = respBody.text;
    if (text.trim().isEmpty) return;
    try {
      final trimmed = text.trim();
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        final decoded = jsonDecode(text);
        respBody.language = json;
        respBody.text = '';
        respBody.text = const JsonEncoder.withIndent('  ').convert(decoded);
      } else if (trimmed.startsWith('<')) {
        respBody.language = xml;
        final pretty = _prettyXml(text);
        if (pretty.isNotEmpty) {
          respBody.text = '';
          respBody.text = pretty;
        }
      }
    } catch (_) {}
  }

  String _prettyXml(String input) {
    var xml = input
        .replaceAll(RegExp(r'>\s*<'), '>\n<')
        .replaceAll(RegExp(r'\r\n?'), '\n');

    final buffer = StringBuffer();
    var indent = 0;
    final lines =
        xml.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty);

    for (final line in lines) {
      final isClosing = line.startsWith('</');
      final isSelfClosing = line.endsWith('/>') ||
          line.startsWith('<?') ||
          line.startsWith('<!');
      final isOpening = line.startsWith('<') && !isClosing && !isSelfClosing;
      final isInline = isOpening && line.contains('</');

      if (isClosing) {
        indent = (indent - 1).clamp(0, 64);
      }

      buffer.writeln('${'  ' * indent}$line');

      if (isOpening && !isInline) {
        indent++;
      }
    }
    return buffer.toString().trimRight();
  }

  /// Fill only the request body from OpenAPI (no parameters)
  void fillRequestBodyExample(Endpoint endpoint) {
    final rb = endpoint.requestBody;
    if (rb == null) {
      if (bodyContentType.value == BodyContentType.json) {
        _setReqBodyText('{}', language: json);
      } else if (bodyContentType.value == BodyContentType.xml) {
        _setReqBodyText(
          '<?xml version="1.0" encoding="UTF-8"?>\n<root/>',
          language: xml,
        );
      }
      return;
    }

    switch (bodyContentType.value) {
      case BodyContentType.json:
        final jsonExample = rb.examples.entries
            .where((e) => e.key.contains('json'))
            .map((e) => e.value)
            .firstOrNull;
        if (jsonExample != null && jsonExample.isNotEmpty) {
          _setReqBodyText(jsonExample, language: json);
        } else if (rb.objectExample != null) {
          _setReqBodyText(
            const JsonEncoder.withIndent('  ').convert(rb.objectExample),
            language: json,
          );
        } else {
          _setReqBodyText('{}', language: json);
        }
        break;
      case BodyContentType.xml:
        final xmlExample = rb.examples.entries
            .where((e) => e.key.contains('xml'))
            .map((e) => e.value)
            .firstOrNull;
        if (xmlExample != null && xmlExample.isNotEmpty) {
          _setReqBodyText(xmlExample, language: xml);
        } else if (rb.objectExample != null) {
          _setReqBodyText(
            _objectToXmlFallback(rb.objectExample!),
            language: xml,
          );
        } else {
          _setReqBodyText(
            '<?xml version="1.0" encoding="UTF-8"?>\n<root/>',
            language: xml,
          );
        }
        break;
      case BodyContentType.formUrlEncoded:
        final formEx = rb.formExamples.entries
            .where((e) =>
                e.key.contains('x-www-form-urlencoded') ||
                e.key.contains('form'))
            .map((e) => e.value)
            .firstOrNull;
        List<MapEntry<String, String>>? fields = formEx;
        if ((fields == null || fields.isEmpty) && rb.objectExample != null) {
          fields = rb.objectExample!.entries
              .map((e) => MapEntry(e.key, e.value?.toString() ?? ''))
              .toList();
        }
        for (final f in formFields) {
          f.dispose();
        }
        formFields.clear();
        if (fields != null && fields.isNotEmpty) {
          for (final entry in fields) {
            formFields.add(FormFieldItem(key: entry.key, value: entry.value));
          }
        } else {
          formFields.add(FormFieldItem());
        }
        break;
    }
  }

  String _objectToXmlFallback(Map<String, dynamic> obj) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    void write(String name, dynamic value, int indent) {
      final pad = '  ' * indent;
      if (value is Map) {
        buffer.writeln('$pad<$name>');
        value.forEach((k, v) => write(k.toString(), v, indent + 1));
        buffer.writeln('$pad</$name>');
      } else if (value is List) {
        for (final item in value) {
          write(name, item, indent);
        }
      } else {
        final text = (value ?? '')
            .toString()
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;');
        buffer.writeln('$pad<$name>$text</$name>');
      }
    }

    write('root', obj, 0);
    return buffer.toString().trimRight();
  }

  void fillExampleValues(Endpoint endpoint) {
    for (final p in endpoint.parameters) {
      final ctrl = getParamController(p.name);
      if (p.example != null && p.example!.isNotEmpty) {
        ctrl.text = p.example!;
      }
    }
    fillRequestBodyExample(endpoint);
  }

  Future<void> sendRequest(Endpoint endpoint) async {
    responseMeta.isSending.value = true;
    responseMeta.clear();
    respBody.text = '';

    try {
      final base = selectedServer.value.isNotEmpty
          ? selectedServer.value
          : baseUrlController.text.trim();
      var path = endpoint.path;

      for (final p in endpoint.parameters
          .where((e) => e.location == ParameterLocation.path)) {
        final val = getParamController(p.name).text;
        path = path.replaceAll('{${p.name}}', Uri.encodeComponent(val));
      }

      final queryParams = <String, String>{};
      for (final p in endpoint.parameters
          .where((e) => e.location == ParameterLocation.query)) {
        final val = getParamController(p.name).text;
        if (val.isNotEmpty) queryParams[p.name] = val;
      }
      queryParams.addAll(auth.buildQueryParams());

      final uri = Uri.parse('$base$path').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      final headers = <String, String>{};
      for (final p in endpoint.parameters
          .where((e) => e.location == ParameterLocation.header)) {
        final val = getParamController(p.name).text;
        if (val.isNotEmpty) headers[p.name] = val;
      }
      headers.addAll(auth.buildHeaders());

      Object? body;
      if (endpoint.requestBody != null) {
        switch (bodyContentType.value) {
          case BodyContentType.json:
            headers['Content-Type'] = BodyContentType.json.mediaType;
            body = reqBody.text;
            break;
          case BodyContentType.xml:
            headers['Content-Type'] = BodyContentType.xml.mediaType;
            body = reqBody.text;
            break;
          case BodyContentType.formUrlEncoded:
            headers['Content-Type'] =
                BodyContentType.formUrlEncoded.mediaType;
            final map = <String, String>{};
            for (final f in formFields) {
              if (f.key.isNotEmpty) {
                map[f.key] = f.value;
              }
            }
            body = map.entries
                .map((e) =>
                    '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
                .join('&');
            break;
        }
      }

      final stopwatch = Stopwatch()..start();
      late http.Response response;

      switch (endpoint.method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(uri, headers: headers, body: body);
          break;
        case 'PUT':
          response = await http.put(uri, headers: headers, body: body);
          break;
        case 'PATCH':
          response = await http.patch(uri, headers: headers, body: body);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers, body: body);
          break;
        default:
          response = await http.get(uri, headers: headers);
      }
      stopwatch.stop();

      responseMeta.apply(
        code: response.statusCode,
        reason: response.reasonPhrase ?? '',
        elapsedMs: stopwatch.elapsedMilliseconds,
        bytes: response.bodyBytes.length,
      );

      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('json')) {
        respBody.language = json;
        try {
          final decoded = jsonDecode(response.body);
          respBody.text =
              const JsonEncoder.withIndent('  ').convert(decoded);
        } catch (_) {
          respBody.text = response.body;
        }
      } else if (contentType.contains('xml')) {
        respBody.language = xml;
        respBody.text = _prettyXml(response.body);
      } else {
        respBody.text = response.body;
      }
    } catch (e) {
      responseMeta.applyError(e);
      respBody.text = e.toString();
    } finally {
      responseMeta.isSending.value = false;
    }
  }

  Future<void> fetchOAuthToken() async {
    try {
      final response = await http.post(
        Uri.parse(auth.tokenUrl.text),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: auth.oauthTokenBody(),
      );
      if (response.statusCode == 200) {
        final map = jsonDecode(response.body) as Map<String, dynamic>;
        auth.accessToken.text = map['access_token']?.toString() ?? '';
      }
    } catch (_) {}
  }

  void fetchSwaggerJson() async {
    final base = baseUrlController.text.trim();
    final url = '$base/api/v3/openapi.json';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var map = jsonDecode(response.body) as Map<String, dynamic>;
        openApiDoc = map;
        endpoints.clear();
        tags.clear();
        extractEndpoints(map);
        extractTagInfo(map);
        extractApiInfo(map);
        extractServers(map, base);
      } else {
        throw Exception('Failed to load openapi: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('fetchSwaggerJson error: $e');
    }
  }

  void extractServers(Map<String, dynamic> map, String fallback) {
    servers.clear();
    if (map['servers'] is List) {
      for (final s in map['servers'] as List) {
        if (s is Map && s['url'] != null) {
          servers.add(s['url'].toString());
        }
      }
    }
    if (servers.isEmpty) {
      servers.add(fallback);
    }
    selectedServer.value = servers.first;
    baseUrlController.text = servers.first;
  }

  void extractApiInfo(Map<String, dynamic> map) {
    developer.log('Extract api info');
    var infos = map['info'] as Map<String, dynamic>;
    apiInfo.value = ApiInfo.fromJson(infos);
  }

  void extractTagInfo(Map<String, dynamic> map) {
    developer.log('Extract tag info');
    if (map['tags'] == null) return;
    var list = List.from(map['tags']);
    for (var t in list) {
      var tag = TagInfo.fromMap(t);
      tags.add(tag);
    }
  }

  void extractEndpoints(Map<String, dynamic> map) {
    developer.log('Extract api endpoints');
    var paths = map['paths'] as Map<String, dynamic>;
    paths.forEach((path, methods) {
      if (methods is Map<String, dynamic>) {
        methods.forEach((method, info) {
          if (info is Map<String, dynamic>) {
            final tags = info['tags']?.cast<String>() ?? <String>[];
            final opId = info['operationId']?.toString() ?? '';
            final summary = info['summary']?.toString() ?? '';
            final description = info['description']?.toString() ?? '';
            final parameters = <Parameter>[];
            final paramsRaw = info['parameters'] as List<dynamic>?;
            final hasSecurity = info['security'] != null;
            if (paramsRaw != null) {
              for (final p in paramsRaw) {
                if (p is Map<String, dynamic>) {
                  parameters.add(Parameter.fromMap(p));
                }
              }
            }

            RequestBody? rb;
            if (info['requestBody'] is Map<String, dynamic>) {
              rb = RequestBody.fromMap(
                info['requestBody'] as Map<String, dynamic>,
                document: map,
              );
            }

            var ep = Endpoint(
              tags: tags,
              path: path,
              method: method.toUpperCase(),
              operationId: opId,
              summary: summary,
              description: description,
              parameters: parameters,
              requestBody: rb,
              security: hasSecurity,
            );

            endpoints.add(ep);
          }
        });
      }
    });
  }

  Map<String, List<int>> getTagIndex() {
    final Map<String, List<int>> tagMap = {};
    for (int i = 0; i < endpoints.length; i++) {
      var ep = endpoints[i];
      for (var tag in ep.tags) {
        tagMap.putIfAbsent(tag, () => []).add(i);
      }
    }
    return tagMap;
  }
}

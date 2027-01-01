import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';

import 'package:api_fox/model/api_info.dart';
import 'package:api_fox/model/auth_config.dart';
import 'package:api_fox/model/auth_type.dart';
import 'package:api_fox/model/body_content_type.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/form_field_item.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:api_fox/model/request_body.dart';
import 'package:api_fox/model/response_meta.dart';
import 'package:api_fox/model/security_scheme.dart';
import 'package:api_fox/model/tag_info.dart';
import 'package:file_picker/file_picker.dart';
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

  var pageIndex = RxInt(-3);

  var endpoints = <Endpoint>[].obs;
  var tags = <TagInfo>[].obs;
  var apiInfo = Rxn<ApiInfo>();
  var selectedEndpoint = Rxn<Endpoint>();
  var selectedTag = Rxn<TagInfo>();

  /// Raw OpenAPI document for $ref resolution and examples
  Map<String, dynamic>? openApiDoc;

  // Base URL / target server
  final baseUrlController = TextEditingController(text: 'http://127.0.0.1:9090');
  // final baseUrlController = TextEditingController(text: 'http://localhost:8080/docs');
  var servers = <String>[].obs;
  var selectedServer = ''.obs;

  // Content type
  var bodyContentType = BodyContentType.json.obs;

  // Form-urlencoded fields
  var formFields = <FormFieldItem>[].obs;

  // File upload (octet-stream / multipart file)
  final selectedFileName = ''.obs;
  final selectedFilePath = ''.obs;
  Uint8List? selectedFileBytes;

  // Auth
  final auth = AuthConfig();

  /// Security schemes parsed from OpenAPI components.securitySchemes
  final securitySchemes = <SecurityScheme>[].obs;

  /// Scheme names selected globally / as default from OpenAPI security
  final defaultSecurityNames = <String>[].obs;

  /// Currently selected security scheme names (multi-select; empty = custom / none)
  final selectedSecuritySchemeNames = <String>{}.obs;

  // Custom request headers (key-value), always available
  final customHeaders = <FormFieldItem>[].obs;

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
    customHeaders.add(FormFieldItem());
  }

  @override
  void onClose() {
    for (var f in formFields) {
      f.dispose();
    }
    for (var h in customHeaders) {
      h.dispose();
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

  void addCustomHeader() {
    customHeaders.add(FormFieldItem());
  }

  void removeCustomHeader(int index) {
    if (customHeaders.length > 1) {
      customHeaders[index].dispose();
      customHeaders.removeAt(index);
    } else if (customHeaders.length == 1) {
      customHeaders[0].keyController.clear();
      customHeaders[0].valueController.clear();
    }
  }

  void addCustomServer(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    if (!servers.contains(trimmed)) {
      servers.add(trimmed);
    }
    selectedServer.value = trimmed;
    baseUrlController.text = trimmed;
  }

  void removeServer(String url) {
    if (servers.length <= 1) return;
    servers.remove(url);
    if (selectedServer.value == url) {
      selectedServer.value = servers.first;
      baseUrlController.text = servers.first;
    }
  }

  /// Toggle a parsed security scheme. Multiple schemes can be active together
  /// (e.g. Bearer + API Key). Fields are filled from the scheme definition.
  void toggleSecurityScheme(SecurityScheme scheme) {
    final name = scheme.name;
    if (selectedSecuritySchemeNames.contains(name)) {
      selectedSecuritySchemeNames.remove(name);
      // Disable corresponding auth type if no other selected scheme maps to it
      final type = scheme.toAuthType();
      final stillNeeded = securitySchemes.any(
        (s) =>
            selectedSecuritySchemeNames.contains(s.name) &&
            s.toAuthType() == type,
      );
      if (!stillNeeded) {
        auth.disable(type);
      }
    } else {
      selectedSecuritySchemeNames.add(name);
      _applySchemeFields(scheme);
      final type = scheme.toAuthType();
      if (type != AuthType.none) {
        auth.enable(type);
      }
    }
    selectedSecuritySchemeNames.refresh();
  }

  /// Apply scheme fields and enable its auth type (does not clear others).
  void applySecurityScheme(SecurityScheme scheme, {bool exclusive = false}) {
    if (exclusive) {
      selectedSecuritySchemeNames
        ..clear()
        ..add(scheme.name);
      auth.setEnabled([scheme.toAuthType()]);
    } else {
      selectedSecuritySchemeNames.add(scheme.name);
      final type = scheme.toAuthType();
      if (type != AuthType.none) auth.enable(type);
    }
    selectedSecuritySchemeNames.refresh();
    _applySchemeFields(scheme);
  }

  void _applySchemeFields(SecurityScheme scheme) {
    final type = scheme.toAuthType();
    switch (type) {
      case AuthType.apiKey:
        if (scheme.apiKeyName != null && scheme.apiKeyName!.isNotEmpty) {
          auth.apiKeyName.text = scheme.apiKeyName!;
        }
        if (scheme.apiKeyIn != null && scheme.apiKeyIn!.isNotEmpty) {
          auth.apiKeyIn.value = scheme.apiKeyIn!;
        }
        break;
      case AuthType.oauth2:
        if (scheme.tokenUrl != null && scheme.tokenUrl!.isNotEmpty) {
          auth.tokenUrl.text = scheme.tokenUrl!;
        }
        if (scheme.scopes.isNotEmpty) {
          auth.scope.text = scheme.scopes.join(' ');
        }
        break;
      case AuthType.bearer:
      case AuthType.basic:
      case AuthType.none:
        break;
    }
  }

  void clearSecuritySchemeSelection() {
    selectedSecuritySchemeNames.clear();
    selectedSecuritySchemeNames.refresh();
  }

  Future<void> pickUploadFile() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.any);
      if (result.isEmpty) return;
      final file = result.single;
      selectedFileName.value = file.name;
      selectedFilePath.value = file.path ?? '';
      selectedFileBytes = await file.xFile.readAsBytes();
      // If bytes not provided (some platforms), try reading from path
      if (selectedFileBytes == null && file.path != null && file.path!.isNotEmpty) {
        selectedFileBytes = await File(file.path!).readAsBytes();
      }
    } catch (e) {
      developer.log('pickUploadFile error: $e');
    }
  }

  void clearUploadFile() {
    selectedFileName.value = '';
    selectedFilePath.value = '';
    selectedFileBytes = null;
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
      } else if (type == BodyContentType.textPlain) {
        _setReqBodyText('', language: json);
      }
      // octet-stream / form types use their own UI; no editor text needed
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
      // text/plain and others: no special formatting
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
    var xml = input.replaceAll(RegExp(r'>\s*<'), '>\n<').replaceAll(RegExp(r'\r\n?'), '\n');

    final buffer = StringBuffer();
    var indent = 0;
    final lines = xml.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty);

    for (final line in lines) {
      final isClosing = line.startsWith('</');
      final isSelfClosing = line.endsWith('/>') || line.startsWith('<?') || line.startsWith('<!');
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
      } else if (bodyContentType.value == BodyContentType.textPlain) {
        _setReqBodyText('', language: json);
      }
      return;
    }

    switch (bodyContentType.value) {
      case BodyContentType.json:
        final jsonExample = rb.examples.entries.where((e) => e.key.contains('json')).map((e) => e.value).firstOrNull;
        if (jsonExample != null && jsonExample.isNotEmpty) {
          _setReqBodyText(jsonExample, language: json);
        } else if (rb.objectExample != null) {
          _setReqBodyText(const JsonEncoder.withIndent('  ').convert(rb.objectExample), language: json);
        } else {
          _setReqBodyText('{}', language: json);
        }
        break;
      case BodyContentType.xml:
        final xmlExample = rb.examples.entries.where((e) => e.key.contains('xml')).map((e) => e.value).firstOrNull;
        if (xmlExample != null && xmlExample.isNotEmpty) {
          _setReqBodyText(xmlExample, language: xml);
        } else if (rb.objectExample != null) {
          _setReqBodyText(
            _objectToXmlFallback(rb.objectExample!),
            language: xml,
          );
        } else {
          _setReqBodyText('<?xml version="1.0" encoding="UTF-8"?>\n<root/>',language: xml);
        }
        break;
      case BodyContentType.formUrlEncoded:
      case BodyContentType.multipartFormData:
        final formEx = rb.formExamples.entries.where((e) => e.key.contains('x-www-form-urlencoded') || e.key.contains('form') || e.key.contains('multipart')).map((e) => e.value).firstOrNull;
        List<MapEntry<String, String>>? fields = formEx;
        if ((fields == null || fields.isEmpty) && rb.objectExample != null) {
          fields = rb.objectExample!.entries.map((e) => MapEntry(e.key, e.value?.toString() ?? '')).toList();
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
      case BodyContentType.textPlain:
        final plainExample = rb.examples.entries.where((e) => e.key.contains('text/plain') || e.key.contains('text/')).map((e) => e.value).firstOrNull;
        if (plainExample != null && plainExample.isNotEmpty) {
          _setReqBodyText(plainExample, language: json);
        } else if (rb.objectExample != null) {
          _setReqBodyText(
            const JsonEncoder.withIndent('  ').convert(rb.objectExample),
            language: json,
          );
        } else {
          _setReqBodyText('', language: json);
        }
        break;
      case BodyContentType.octetStream:
        // File is selected via UI; nothing to put in the text editor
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
        final text = (value ?? '').toString().replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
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
      var base = selectedServer.value.isNotEmpty ? selectedServer.value.trim() : baseUrlController.text.trim();
      if (base.isEmpty) {
        base = 'http://127.0.0.1:9090';
      }
      // Ensure base has scheme; otherwise Uri.parse treats it as path-only
      if (!base.contains('://')) {
        base = 'http://$base';
      }
      // Normalize: remove trailing slash so path join is clean
      if (base.endsWith('/')) {
        base = base.substring(0, base.length - 1);
      }

      var path = endpoint.path;
      if (!path.startsWith('/')) {
        path = '/$path';
      }

      for (final p in endpoint.parameters.where((e) => e.location == ParameterLocation.path)) {
        final val = getParamController(p.name).text;
        path = path.replaceAll('{${p.name}}', Uri.encodeComponent(val));
      }

      final queryParams = <String, String>{};
      for (final p in endpoint.parameters.where((e) => e.location == ParameterLocation.query)) {
        final val = getParamController(p.name).text;
        if (val.isNotEmpty) queryParams[p.name] = val;
      }
      queryParams.addAll(auth.buildQueryParams());

      final uri = Uri.parse('$base$path').replace(
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      if (!uri.hasScheme || !uri.hasAuthority) {
        throw ArgumentError(
          'Invalid request URI (no host): $uri. '
          'Please set a full base URL like http://host:port',
        );
      }

      final headers = <String, String>{};
      for (final p in endpoint.parameters.where((e) => e.location == ParameterLocation.header)) {
        final val = getParamController(p.name).text;
        if (val.isNotEmpty) headers[p.name] = val;
      }
      // Custom headers (user-added)
      for (final h in customHeaders) {
        if (h.key.trim().isNotEmpty) {
          headers[h.key.trim()] = h.value;
        }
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
          case BodyContentType.textPlain:
            headers['Content-Type'] = BodyContentType.textPlain.mediaType;
            body = reqBody.text;
            break;
          case BodyContentType.formUrlEncoded:
            headers['Content-Type'] = BodyContentType.formUrlEncoded.mediaType;
            final map = <String, String>{};
            for (final f in formFields) {
              if (f.key.isNotEmpty) {
                map[f.key] = f.value;
              }
            }
            body = map.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
            break;
          case BodyContentType.octetStream:
            headers['Content-Type'] = BodyContentType.octetStream.mediaType;
            if (selectedFileBytes != null) {
              body = selectedFileBytes;
            } else if (selectedFilePath.value.isNotEmpty) {
              body = await File(selectedFilePath.value).readAsBytes();
            } else {
              throw ArgumentError(
                'No file selected for application/octet-stream body',
              );
            }
            break;
          case BodyContentType.multipartFormData:
            // Handled specially below with MultipartRequest
            break;
        }
      }

      final stopwatch = Stopwatch()..start();
      late http.Response response;

      if (endpoint.requestBody != null && bodyContentType.value == BodyContentType.multipartFormData) {
        // MultipartRequest: do not set Content-Type manually (boundary is added)
        final request = http.MultipartRequest(
          endpoint.method.toUpperCase(),
          uri,
        );
        request.headers.addAll(headers);
        for (final f in formFields) {
          if (f.key.isNotEmpty) {
            request.fields[f.key] = f.value;
          }
        }
        // Attach selected file if any (common field name: file / additionalMetadata)
        if (selectedFileBytes != null || selectedFilePath.value.isNotEmpty) {
          final bytes = selectedFileBytes ?? await File(selectedFilePath.value).readAsBytes();
          final filename = selectedFileName.value.isNotEmpty ? selectedFileName.value : 'file';
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: filename,
            ),
          );
        }
        final streamed = await request.send();
        response = await http.Response.fromStream(streamed);
      } else {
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
      }
      stopwatch.stop();

      // Flatten multi-value headers to single string for display
      final respHeaders = <String, String>{};
      response.headers.forEach((k, v) {
        respHeaders[k] = v;
      });

      responseMeta.apply(
        code: response.statusCode,
        reason: response.reasonPhrase ?? '',
        elapsedMs: stopwatch.elapsedMilliseconds,
        bytes: response.bodyBytes.length,
        responseHeaders: respHeaders,
      );

      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('json')) {
        respBody.language = json;
        try {
          final decoded = jsonDecode(response.body);
          respBody.text = const JsonEncoder.withIndent('  ').convert(decoded);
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
        securitySchemes.clear();
        defaultSecurityNames.clear();
        selectedSecuritySchemeNames.clear();
        auth.enabledTypes.clear();
        extractEndpoints(map);
        extractTagInfo(map);
        extractApiInfo(map);
        extractServers(map, base);
        extractSecuritySchemes(map);
      } else {
        throw Exception('Failed to load openapi: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('fetchSwaggerJson error: $e');
    }
  }

  void extractServers(Map<String, dynamic> map, String fallback) {
    servers.clear();
    final fallbackUri = Uri.tryParse(fallback);
    if (map['servers'] is List) {
      for (final s in map['servers'] as List) {
        if (s is Map && s['url'] != null) {
          var url = s['url'].toString().trim();
          // Resolve relative server URLs against the fallback base (OpenAPI allows relative server urls)
          if (url.isNotEmpty && !url.contains('://')) {
            if (fallbackUri != null && fallbackUri.hasScheme && fallbackUri.hasAuthority) {
              // Join base origin + relative path
              final baseOrigin = '${fallbackUri.scheme}://${fallbackUri.authority}';
              if (url.startsWith('/')) {
                url = '$baseOrigin$url';
              } else {
                // relative path – append to base path
                final basePath = fallbackUri.path.endsWith('/') ? fallbackUri.path : '${fallbackUri.path}/';
                url = '$baseOrigin$basePath$url';
              }
            } else if (fallback.isNotEmpty) {
              // Fallback itself may be origin-only
              final base = fallback.endsWith('/') ? fallback.substring(0, fallback.length - 1) : fallback;
              url = url.startsWith('/') ? '$base$url' : '$base/$url';
            }
          }
          if (url.isNotEmpty) {
            servers.add(url);
          }
        }
      }
    }
    if (servers.isEmpty) {
      servers.add(fallback.isNotEmpty ? fallback : 'http://127.0.0.1:9090');
    }
    selectedServer.value = servers.first;
    baseUrlController.text = servers.first;
  }

  void extractSecuritySchemes(Map<String, dynamic> map) {
    securitySchemes.clear();
    defaultSecurityNames.clear();

    final components = map['components'];
    if (components is Map && components['securitySchemes'] is Map) {
      final schemes = components['securitySchemes'] as Map;
      schemes.forEach((name, value) {
        if (value is Map<String, dynamic>) {
          securitySchemes.add(SecurityScheme.fromMap(name.toString(), value));
        } else if (value is Map) {
          securitySchemes.add(
            SecurityScheme.fromMap(name.toString(), Map<String, dynamic>.from(value)),
          );
        }
      });
    }

    // Global security requirement (first requirement object)
    if (map['security'] is List) {
      for (final req in map['security'] as List) {
        if (req is Map) {
          for (final key in req.keys) {
            final name = key.toString();
            if (!defaultSecurityNames.contains(name)) {
              defaultSecurityNames.add(name);
            }
          }
        }
      }
    }

    // Apply all schemes listed in the first global security requirement
    // (OpenAPI AND semantics within one requirement object).
    if (defaultSecurityNames.isNotEmpty) {
      for (final name in defaultSecurityNames) {
        final match = securitySchemes.where((s) => s.name == name);
        if (match.isNotEmpty) {
          applySecurityScheme(match.first);
        }
      }
    }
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

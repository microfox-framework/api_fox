import 'dart:convert';
import 'dart:developer' as developer;

import 'package:api_fox/model/api_info.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:api_fox/model/request_body.dart';
import 'package:api_fox/model/tag_info.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:get/get.dart';
import 'package:highlight/languages/json.dart';
import 'package:http/http.dart' as http;

class OpenApiController extends GetxController {
  final reqBody = CodeController(language: json);
  final respBody = CodeController(language: json);

  var endpoints = <Endpoint>[].obs;
  var tags = <TagInfo>[].obs;
  var apiInfo = Rxn<ApiInfo>();
  var selectedEndpoint = Rxn<Endpoint>();
  var selectedTag = Rxn<TagInfo>();

  void fetchSwaggerJson() async {
    final response = await http.get(
      Uri.parse('http://localhost:9090/api/v3/openapi.json'),
    );

    if (response.statusCode == 200) {
      var map = jsonDecode(response.body) as Map<String, dynamic>;
      extractEndpoints(map);
      extractTagInfo(map);
      extractApiInfo(map);
    } else {
      throw Exception('Failed to load posts');
    }
  }

  void extractApiInfo(Map<String, dynamic> map) {
    developer.log('Extract api info');
    var infos = map['info'] as Map<String, dynamic>;
    apiInfo.value = ApiInfo.fromJson(infos);
  }

  void extractTagInfo(Map<String, dynamic> map) {
    developer.log('Extract tag info');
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
            final tags = info['tags'].cast<String>() ?? <String>[];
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
              );
            } else if (info['consumes'] is List) {
              // swagger2: consumes and schema may be in parameters (in: body)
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

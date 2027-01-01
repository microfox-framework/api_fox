import 'package:api_fox/component/body.dart';
import 'package:api_fox/component/method.dart';
import 'package:api_fox/component/parameter_field.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/auth_type.dart';
import 'package:api_fox/model/body_content_type.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});

  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  final _openApiController = Get.find<OpenApiController>();

  int _reqTabIndex = 0;
  int _respTabIndex = 0;

  InputDecoration _fieldDecoration() {
    return const InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Color.fromRGBO(34, 40, 40, 255),
      contentPadding: EdgeInsets.all(10),
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Colors.orange),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var endpoint = _openApiController.selectedEndpoint.value!;
    ensureValidTab(endpoint);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              endpoint.tags.isNotEmpty ? endpoint.tags.first.toUpperCase() : '',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
              ),
            ),
            Container(
              padding: EdgeInsets.all(12),
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                border: BoxBorder.all(color: Colors.white10),
                color: Color.fromRGBO(34, 40, 40, 255),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _openApiController.selectedTag.value?.description ?? '',
                ),
              ),
            ),
            Text(
              endpoint.summary,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              spacing: 8,
              children: [
                Method(
                  method: endpoint.method,
                  selected: false,
                  height: 32,
                ),
                Expanded(
                  child: Container(
                    height: 34,
                    padding: EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      border: BoxBorder.all(color: Colors.white10),
                      color: Color.fromRGBO(34, 40, 40, 255),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        endpoint.path,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontFamily: 'IBMPlexMono',
                          fontWeight: FontWeight.w100,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {
                      _openApiController.fillExampleValues(endpoint);
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(55, 57, 66, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: Text('Example', style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: _openApiController.responseMeta.isSending.value ? null : () => _openApiController.sendRequest(endpoint),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromRGBO(99, 102, 241, 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Icon(Icons.send, size: 14, color: Colors.white),
                          Text(
                            _openApiController.responseMeta.isSending.value ? 'Sending...' : 'Send',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            requestTabs(endpoint),
            if (_reqTabIndex == 0 || _reqTabIndex == 1)
              Column(
                spacing: 8,
                children: endpoint.parameters
                    .where((item) {
                      switch (_reqTabIndex) {
                        case 0:
                          return item.location == ParameterLocation.path;
                        case 1:
                          return item.location == ParameterLocation.query;
                        default:
                          return false;
                      }
                    })
                    .map((item) => ParameterField(parameter: item))
                    .toList(),
              ),
            if (_reqTabIndex == 2) headersSection(endpoint),
            if (containBody(endpoint) && _reqTabIndex == 3) requestBodySection(),
            if (_reqTabIndex == 4) authTabSection(endpoint),

            Divider(color: Colors.white30),
            status(),
            responseTabs(endpoint),
            if (_respTabIndex == 0) responseBodySection(),
            if (_respTabIndex == 1) responseHeadersSection(),
          ],
        ),
      ),
    );
  }

  Widget requestBodySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          spacing: 4,
          children: [
            _contentTypeChip('JSON', BodyContentType.json),
            _contentTypeChip('XML', BodyContentType.xml),
            _contentTypeChip('x-www-form-urlencoded', BodyContentType.formUrlEncoded),
            _contentTypeChip('text/plain', BodyContentType.textPlain),
            _contentTypeChip('multipart/form-data', BodyContentType.multipartFormData),
            _contentTypeChip('octet-stream', BodyContentType.octetStream),
            Spacer(),
            Obx(() {
              final t = _openApiController.bodyContentType.value;
              if (t == BodyContentType.formUrlEncoded || t == BodyContentType.multipartFormData || t == BodyContentType.octetStream) {
                return const SizedBox.shrink();
              }
              return SizedBox(
                height: 28,
                child: ElevatedButton(
                  onPressed: () => _openApiController.prettyFormatRequestBody(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(55, 57, 66, 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    'Pretty',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              );
            }),
          ],
        ),
        Obx(() {
          final t = _openApiController.bodyContentType.value;
          if (t == BodyContentType.formUrlEncoded) {
            return formUrlEncodedSection();
          } else if (t == BodyContentType.multipartFormData) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                formUrlEncodedSection(),
                fileUploadSection(),
              ],
            );
          } else if (t == BodyContentType.octetStream) {
            return fileUploadSection();
          } else {
            return Body(
              controller: _openApiController.reqBody,
            );
          }
        }),
      ],
    );
  }

  Widget _contentTypeChip(String label, BodyContentType type) {
    return Obx(() {
      final selected = _openApiController.bodyContentType.value == type;
      return InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: () {
          _openApiController.setBodyContentType(type);
          setState(() {});
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? Colors.blue : Colors.white30,
            ),
            color: selected ? Color.fromRGBO(99, 102, 241, 0.3) : Colors.transparent,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'cairo',
              color: selected ? Colors.white : Colors.white30,
            ),
          ),
        ),
      );
    });
  }

  Widget formUrlEncodedSection() {
    return Obx(() {
      return Column(
        spacing: 8,
        children: [
          ...List.generate(_openApiController.formFields.length, (index) {
            final field = _openApiController.formFields[index];
            return Container(
              padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Color.fromRGBO(55, 57, 66, 1),
                border: BoxBorder.all(color: Colors.white24),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TextField(
                      controller: field.keyController,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 12,
                      ),
                      decoration: _fieldDecoration().copyWith(hintText: 'Key'),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: field.valueController,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 12,
                      ),
                      decoration: _fieldDecoration().copyWith(hintText: 'Value'),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.remove_circle_outline, size: 18, color: Colors.redAccent),
                    onPressed: () {
                      _openApiController.removeFormField(index);
                    },
                  ),
                ],
              ),
            );
          }),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: 28,
              child: ElevatedButton(
                onPressed: () => _openApiController.addFormField(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(55, 57, 66, 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: Text(
                  '+ Add Field',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget fileUploadSection() {
    return Obx(() {
      final name = _openApiController.selectedFileName.value;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(34, 40, 40, 255),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name.isEmpty ? 'No file selected' : name,
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 12,
                  color: name.isEmpty ? Colors.white38 : Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 28,
              child: ElevatedButton(
                onPressed: () => _openApiController.pickUploadFile(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(55, 57, 66, 1),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text(
                  'Select File',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
            if (name.isNotEmpty) ...[
              const SizedBox(width: 8),
              SizedBox(
                height: 28,
                child: ElevatedButton(
                  onPressed: () => _openApiController.clearUploadFile(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(80, 40, 40, 1),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget responseBodySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            height: 28,
            child: ElevatedButton(
              onPressed: () => _openApiController.prettyFormatResponseBody(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromRGBO(55, 57, 66, 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                padding: EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(
                'Pretty',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ),
        Body(controller: _openApiController.respBody),
      ],
    );
  }

  Widget responseHeadersSection() {
    return Obx(
      () {
        final headers = _openApiController.responseMeta.headers;
        if (headers.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(34, 40, 40, 255),
              border: Border.all(color: Colors.white10),
            ),
            child: const Text(
              'No response headers (send a request first)',
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 12,
                color: Colors.white38,
              ),
            ),
          );
        }
        final entries = headers.entries.toList()..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color.fromRGBO(34, 40, 40, 255),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              for (final e in entries)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white10)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 300,
                        child: Text(
                          e.key,
                          style: const TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 12,
                            color: Colors.orangeAccent,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          e.value,
                          style: const TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget status() {
    return Obx(
      () {
        final meta = _openApiController.responseMeta;
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 4,
          children: [
            Text('Status : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              meta.statusCode.value.isEmpty ? '-' : '${meta.statusCode.value} ${meta.statusText.value}',
              style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
            ),
            SizedBox(width: 12),
            Text('Time : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              meta.responseTime.value.isEmpty ? '-' : meta.responseTime.value,
              style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
            ),
            SizedBox(width: 12),
            Text('Size : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              meta.responseSize.value.isEmpty ? '-' : meta.responseSize.value,
              style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
            ),
          ],
        );
      },
    );
  }

  Widget _reqTab(String label, int index, {double width = 130}) {
    return InkWell(
      mouseCursor: SystemMouseCursors.click,
      onTap: () => setState(() => _reqTabIndex = index),
      child: Container(
        width: width,
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: _reqTabIndex == index ? Colors.blue : Colors.white30,
              width: _reqTabIndex == index ? 3 : 1,
            ),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'cairo',
              color: _reqTabIndex == index ? Colors.white : Colors.white30,
            ),
          ),
        ),
      ),
    );
  }

  Widget requestTabs(Endpoint endpoint) {
    return Row(
      spacing: 8,
      children: [
        if (containPathParam(endpoint)) _reqTab('Path Parameters', 0),
        if (containQueryParam(endpoint)) _reqTab('Query Parameters', 1),
        // Headers always available so users can add custom headers
        _reqTab('Headers', 2),
        if (containBody(endpoint)) _reqTab('Request Body', 3),
        // Auth mechanism selection for this API
        _reqTab('Auth', 4, width: 80),
      ],
    );
  }

  Widget responseTabs(Endpoint endpoint) {
    return Row(
      spacing: 8,
      children: [
        InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: () => setState(() => _respTabIndex = 0),
          child: Container(
            width: 130,
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: _respTabIndex == 0 ? Colors.blue : Colors.white30,
                  width: _respTabIndex == 0 ? 3 : 1,
                ),
              ),
            ),
            child: Center(
              child: Text(
                'Response Body',
                style: TextStyle(
                  fontFamily: 'cairo',
                  color: _respTabIndex == 0 ? Colors.white : Colors.white30,
                ),
              ),
            ),
          ),
        ),
        InkWell(
          mouseCursor: SystemMouseCursors.click,
          onTap: () => setState(() => _respTabIndex = 1),
          child: Container(
            width: 130,
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: _respTabIndex == 1 ? Colors.blue : Colors.white30,
                  width: _respTabIndex == 1 ? 3 : 1,
                ),
              ),
            ),
            child: Center(
              child: Text(
                'Headers',
                style: TextStyle(
                  fontFamily: 'cairo',
                  color: _respTabIndex == 1 ? Colors.white : Colors.white30,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool containPathParam(Endpoint ep) {
    return ep.parameters.any((item) => item.location == ParameterLocation.path);
  }

  bool containQueryParam(Endpoint ep) {
    return ep.parameters.any(
      (item) => item.location == ParameterLocation.query,
    );
  }

  bool containHeaderParam(Endpoint ep) {
    return ep.parameters.any(
      (item) => item.location == ParameterLocation.header,
    );
  }

  bool containBody(Endpoint ep) {
    return ep.requestBody != null;
  }

  void ensureValidTab(Endpoint endpoint) {
    final availableTabs = <int>[
      if (containPathParam(endpoint)) 0,
      if (containQueryParam(endpoint)) 1,
      2, // Headers always available
      if (containBody(endpoint)) 3,
      4, // Auth always available
    ];

    if (!availableTabs.contains(_reqTabIndex)) {
      _reqTabIndex = availableTabs.first;
    }
  }

  Widget headersSection(Endpoint endpoint) {
    final openApiHeaders = endpoint.parameters.where((p) => p.location == ParameterLocation.header).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (openApiHeaders.isNotEmpty) ...[
          Text(
            'From OpenAPI',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          ...openApiHeaders.map((item) => ParameterField(parameter: item)),
        ],
        Row(
          children: [
            Text(
              'Custom Headers',
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
            Spacer(),
            TextButton.icon(
              onPressed: () => _openApiController.addCustomHeader(),
              icon: Icon(Icons.add, size: 16, color: Colors.white70),
              label: Text('Add', style: TextStyle(color: Colors.white70, fontSize: 12)),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
        Obx(() {
          return Column(
            spacing: 8,
            children: List.generate(_openApiController.customHeaders.length, (index) {
              final field = _openApiController.customHeaders[index];
              return Container(
                padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(55, 57, 66, 1),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: field.keyController,
                        style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
                        decoration: _fieldDecoration().copyWith(hintText: 'Header name'),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: field.valueController,
                        style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
                        decoration: _fieldDecoration().copyWith(hintText: 'Value'),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.remove_circle_outline, size: 18, color: Colors.redAccent),
                      onPressed: () => _openApiController.removeCustomHeader(index),
                    ),
                  ],
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Widget authTabSection(Endpoint endpoint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          'Enable one or more auth mechanisms for requests (e.g. Bearer + API Key).',
          style: TextStyle(fontSize: 12, color: Colors.white54),
        ),
        if (endpoint.security)
          Text(
            'This operation declares security in the OpenAPI document.',
            style: TextStyle(fontSize: 11, color: Colors.orangeAccent),
          ),
        Obx(() {
          final schemes = _openApiController.securitySchemes;
          if (schemes.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text('From OpenAPI', style: TextStyle(fontSize: 12, color: Colors.white54)),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: schemes.map((s) {
                  final selected = _openApiController.selectedSecuritySchemeNames.contains(s.name);
                  return FilterChip(
                    label: Text(
                      '${s.name} (${s.toAuthType().label})',
                      style: TextStyle(fontSize: 12, fontFamily: 'cairo'),
                    ),
                    selected: selected,
                    selectedColor: Color.fromRGBO(99, 102, 241, 0.45),
                    checkmarkColor: Colors.white,
                    backgroundColor: Color.fromRGBO(34, 40, 40, 255),
                    labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70),
                    side: BorderSide(color: selected ? Colors.indigoAccent : Colors.white24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    onSelected: (_) => _openApiController.toggleSecurityScheme(s),
                  );
                }).toList(),
              ),
            ],
          );
        }),
        Text('Mechanisms', style: TextStyle(fontSize: 12, color: Colors.white54)),
        Obx(() {
          final enabled = _openApiController.auth.enabledTypes;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in [
                AuthType.basic,
                AuthType.bearer,
                AuthType.apiKey,
                AuthType.oauth2,
              ])
                FilterChip(
                  label: Text(t.label, style: TextStyle(fontSize: 12)),
                  selected: enabled.contains(t),
                  selectedColor: Color.fromRGBO(99, 102, 241, 0.45),
                  checkmarkColor: Colors.white,
                  backgroundColor: Color.fromRGBO(34, 40, 40, 255),
                  labelStyle: TextStyle(color: enabled.contains(t) ? Colors.white : Colors.white70),
                  side: BorderSide(color: enabled.contains(t) ? Colors.indigoAccent : Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  onSelected: (_) => _openApiController.auth.toggle(t),
                ),
              FilterChip(
                label: Text('No Auth', style: TextStyle(fontSize: 12)),
                selected: enabled.isEmpty,
                selectedColor: Color.fromRGBO(80, 80, 80, 0.5),
                backgroundColor: Color.fromRGBO(34, 40, 40, 255),
                labelStyle: TextStyle(color: enabled.isEmpty ? Colors.white : Colors.white70),
                side: BorderSide(color: enabled.isEmpty ? Colors.white54 : Colors.white24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                onSelected: (_) {
                  _openApiController.auth.enabledTypes.clear();
                  _openApiController.auth.enabledTypes.refresh();
                  _openApiController.clearSecuritySchemeSelection();
                },
              ),
            ],
          );
        }),
        Obx(() {
          final enabled = _openApiController.auth.enabledTypes;
          if (enabled.isEmpty) {
            return Text(
              'No authentication will be sent.',
              style: TextStyle(fontSize: 11, color: Colors.white38),
            );
          }
          final labels = enabled.map((t) => t.label).join(' + ');
          return Text(
            'Active: $labels. Credentials are set on the Authentication page.',
            style: TextStyle(fontSize: 11, color: Colors.white38),
          );
        }),
      ],
    );
  }
}

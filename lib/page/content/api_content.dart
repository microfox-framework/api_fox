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

class ApiContent extends StatefulWidget {
  const ApiContent({super.key});

  @override
  State<ApiContent> createState() => _ApiContentState();
}

class _ApiContentState extends State<ApiContent> {
  final openApiController = Get.find<OpenApiController>();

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
    var endpoint = openApiController.selectedEndpoint.value!;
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
                  openApiController.selectedTag.value?.description ?? '',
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
            // Target server / Base URL
            serverSelector(),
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
                      openApiController.fillExampleValues(endpoint);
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
                      onPressed: openApiController.responseMeta.isSending.value ? null : () => openApiController.sendRequest(endpoint),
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
                            openApiController.responseMeta.isSending.value ? 'Sending...' : 'Send',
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
            if (_reqTabIndex != 3 && _reqTabIndex != 4)
              Column(
                spacing: 8,
                children: endpoint.parameters
                    .where((item) {
                      switch (_reqTabIndex) {
                        case 0:
                          return item.location == ParameterLocation.path;
                        case 1:
                          return item.location == ParameterLocation.query;
                        case 2:
                          return item.location == ParameterLocation.header;
                        default:
                          return false;
                      }
                    })
                    .map((item) => ParameterField(parameter: item))
                    .toList(),
              ),
            if (containBody(endpoint) && _reqTabIndex == 3) requestBodySection(),
            if (containSecurity(endpoint) && _reqTabIndex == 4) authorizationSection(),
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

  Widget serverSelector() {
    return Row(
      spacing: 8,
      children: [
        Text('Server', style: TextStyle(fontSize: 12, color: Colors.grey)),
        Expanded(
          child: Obx(() {
            if (openApiController.servers.isEmpty) {
              return TextField(
                controller: openApiController.baseUrlController,
                style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
                decoration: _fieldDecoration().copyWith(
                  hintText: 'http://IP:Port',
                ),
              );
            }
            return Container(
              height: 34,
              padding: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: BoxBorder.all(color: Colors.white10),
                color: Color.fromRGBO(34, 40, 40, 255),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: openApiController.selectedServer.value.isEmpty ? openApiController.servers.first : openApiController.selectedServer.value,
                  isExpanded: true,
                  dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                  style: TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 12,
                    color: Colors.white,
                  ),
                  items: openApiController.servers
                      .map(
                        (s) => DropdownMenuItem(value: s, child: Text(s)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      openApiController.selectedServer.value = v;
                      openApiController.baseUrlController.text = v;
                    }
                  },
                ),
              ),
            );
          }),
        ),
        SizedBox(
          height: 32,
          child: ElevatedButton(
            onPressed: () {
              openApiController.baseUrlController.text = openApiController.selectedServer.value.isNotEmpty ? openApiController.selectedServer.value : openApiController.baseUrlController.text;
              openApiController.fetchSwaggerJson();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromRGBO(55, 57, 66, 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            child: Text('Load', style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget requestBodySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _contentTypeChip('JSON', BodyContentType.json),
            _contentTypeChip('XML', BodyContentType.xml),
            _contentTypeChip(
              'x-www-form-urlencoded',
              BodyContentType.formUrlEncoded,
            ),
            _contentTypeChip('text/plain', BodyContentType.textPlain),
            _contentTypeChip(
              'multipart/form-data',
              BodyContentType.multipartFormData,
            ),
            _contentTypeChip(
              'octet-stream',
              BodyContentType.octetStream,
            ),
            Obx(() {
              final t = openApiController.bodyContentType.value;
              if (t == BodyContentType.formUrlEncoded ||
                  t == BodyContentType.multipartFormData ||
                  t == BodyContentType.octetStream) {
                return const SizedBox.shrink();
              }
              return SizedBox(
                height: 28,
                child: ElevatedButton(
                  onPressed: () => openApiController.prettyFormatRequestBody(),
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
          final t = openApiController.bodyContentType.value;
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
              controller: openApiController.reqBody,
            );
          }
        }),
      ],
    );
  }

  Widget _contentTypeChip(String label, BodyContentType type) {
    return Obx(() {
      final selected = openApiController.bodyContentType.value == type;
      return InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: () {
          openApiController.setBodyContentType(type);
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
          ...List.generate(openApiController.formFields.length, (index) {
            final field = openApiController.formFields[index];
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
                      openApiController.removeFormField(index);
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
                onPressed: () => openApiController.addFormField(),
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
      final name = openApiController.selectedFileName.value;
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
                onPressed: () => openApiController.pickUploadFile(),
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
                  onPressed: () => openApiController.clearUploadFile(),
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

  Widget authorizationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Text('Type', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Container(
              height: 34,
              padding: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: BoxBorder.all(color: Colors.white10),
                color: Color.fromRGBO(34, 40, 40, 255),
              ),
              child: Obx(
                () => DropdownButtonHideUnderline(
                  child: DropdownButton<AuthType>(
                    value: openApiController.auth.authType.value,
                    dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                    style: TextStyle(
                      fontFamily: 'cairo',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                    items: AuthType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        openApiController.auth.authType.value = v;
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        Obx(() {
          final auth = openApiController.auth;
          switch (auth.authType.value) {
            case AuthType.basic:
              return Column(
                spacing: 8,
                children: [
                  _authField('Username', auth.username),
                  _authField('Password', auth.password, obscure: true),
                ],
              );
            case AuthType.bearer:
              return _authField('Token', auth.bearerToken);
            case AuthType.apiKey:
              return Column(
                spacing: 8,
                children: [
                  _authField('Key', auth.apiKeyName),
                  _authField('Value', auth.apiKeyValue),
                  Row(
                    spacing: 8,
                    children: [
                      Text('Add to', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Obx(
                        () => DropdownButton<String>(
                          value: auth.apiKeyIn.value,
                          dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                          style: TextStyle(
                            fontFamily: 'cairo',
                            fontSize: 13,
                            color: Colors.white,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'header', child: Text('Header')),
                            DropdownMenuItem(value: 'query', child: Text('Query Params')),
                          ],
                          onChanged: (v) {
                            if (v != null) auth.apiKeyIn.value = v;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              );
            case AuthType.oauth2:
              return Column(
                spacing: 8,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Text('Grant Type', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Obx(
                        () => DropdownButton<String>(
                          value: auth.grantType.value,
                          dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                          style: TextStyle(
                            fontFamily: 'cairo',
                            fontSize: 13,
                            color: Colors.white,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'client_credentials',
                              child: Text('Client Credentials'),
                            ),
                            DropdownMenuItem(
                              value: 'password',
                              child: Text('Password'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) auth.grantType.value = v;
                          },
                        ),
                      ),
                    ],
                  ),
                  _authField('Token URL', auth.tokenUrl),
                  _authField('Client ID', auth.clientId),
                  _authField('Client Secret', auth.clientSecret, obscure: true),
                  _authField('Scope', auth.scope),
                  _authField('Access Token', auth.accessToken),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      height: 32,
                      child: ElevatedButton(
                        onPressed: () => openApiController.fetchOAuthToken(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromRGBO(99, 102, 241, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: Text(
                          'Get Token',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            case AuthType.none:
              return Text(
                'No authentication required.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              );
          }
        }),
      ],
    );
  }

  Widget _authField(String label, TextEditingController controller, {bool obscure = false}) {
    return Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            obscureText: obscure,
            style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
            decoration: _fieldDecoration(),
          ),
        ),
      ],
    );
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
              onPressed: () => openApiController.prettyFormatResponseBody(),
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
        Body(controller: openApiController.respBody),
      ],
    );
  }

  Widget responseHeadersSection() {
    return Obx(() {
      final headers = openApiController.responseMeta.headers;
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
      final entries = headers.entries.toList()
        ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.white10),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 200,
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
    });
  }

  Widget status() {
    return Obx(
      () {
        final meta = openApiController.responseMeta;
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

  Widget requestTabs(Endpoint endpoint) {
    return Row(
      spacing: 8,
      children: [
        if (containPathParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _reqTabIndex = 0),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _reqTabIndex == 0 ? Colors.blue : Colors.white30,
                    width: _reqTabIndex == 0 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Path Parameters',
                  style: TextStyle(
                    fontFamily: 'cairo',
                    color: _reqTabIndex == 0 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containQueryParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _reqTabIndex = 1),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _reqTabIndex == 1 ? Colors.blue : Colors.white30,
                    width: _reqTabIndex == 1 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Query Parameters',
                  style: TextStyle(
                    fontFamily: 'cairo',
                    color: _reqTabIndex == 1 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containHeaderParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _reqTabIndex = 2),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _reqTabIndex == 2 ? Colors.blue : Colors.white30,
                    width: _reqTabIndex == 2 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Headers',
                  style: TextStyle(
                    fontFamily: 'cairo',
                    color: _reqTabIndex == 2 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containBody(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _reqTabIndex = 3),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _reqTabIndex == 3 ? Colors.blue : Colors.white30,
                    width: _reqTabIndex == 3 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Request Body',
                  style: TextStyle(
                    fontFamily: 'cairo',
                    color: _reqTabIndex == 3 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containSecurity(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _reqTabIndex = 4),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _reqTabIndex == 4 ? Colors.blue : Colors.white30,
                    width: _reqTabIndex == 4 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Authorization',
                  style: TextStyle(
                    fontFamily: 'cairo',
                    color: _reqTabIndex == 4 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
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

  bool containSecurity(Endpoint ep) {
    return true;
  }

  bool containBody(Endpoint ep) {
    return ep.requestBody != null;
  }

  void ensureValidTab(Endpoint endpoint) {
    final availableTabs = <int>[
      if (containPathParam(endpoint)) 0,
      if (containQueryParam(endpoint)) 1,
      if (containHeaderParam(endpoint)) 2,
      if (containBody(endpoint)) 3,
      if (containSecurity(endpoint)) 4,
    ];

    if (availableTabs.isEmpty) {
      _reqTabIndex = 0;
      return;
    }
    if (!availableTabs.contains(_reqTabIndex)) {
      _reqTabIndex = availableTabs.first;
    }
  }
}

import 'package:api_fox/component/body.dart';
import 'package:api_fox/component/method.dart';
import 'package:api_fox/component/parameter_field.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:code_editor/code_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_highlight/themes/darcula.dart';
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

  late EditorModel requestBodyEditor;

  @override
  void initState() {
    super.initState();

    requestBodyEditor = EditorModel(
      files: [
        FileEditor(
          name: 'request.json',
          language: 'json',
          code: openApiController.reqBody.text,
          readonly: false,
        ),
      ],
      styleOptions: EditorModelStyleOptions(
        fontFamily: 'IBMPlexMono',
        fontSize: 14,
        lineHeight: 1.5,
        theme: darculaTheme,
        editorColor: const Color(0xFF282828),
        editorBorderColor: Colors.transparent,
        padding: const EdgeInsets.all(12),
        showUndoRedoButtons: true,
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
              endpoint.tags.first.toUpperCase(),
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
                child: Text(openApiController.selectedTag.value!.description),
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
                    onPressed: () {},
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
                        Text('Send', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            requestTabs(endpoint),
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
            if (containBody(endpoint) && _reqTabIndex == 3)
              Body(controller: openApiController.reqBody),
            Divider(color: Colors.white30),
            status(),
            responseTabs(endpoint),
            if (_respTabIndex == 0)
              Body(controller: openApiController.respBody),
          ],
        ),
      ),
    );
  }

  Widget status() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 4,
      children: [
        Text('Status : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          '200 OK',
          style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
        ),
        SizedBox(width: 12),
        Text('Time : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          '2311 ms',
          style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
        ),
        SizedBox(width: 12),
        Text('Size : ', style: TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          '1.45 KB',
          style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
        ),
      ],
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
    return ep.security;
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

    if (!availableTabs.contains(_reqTabIndex)) {
      _reqTabIndex = availableTabs.first;
    }
  }
}

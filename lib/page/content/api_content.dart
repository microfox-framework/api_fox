import 'package:api_fox/component/method.dart';
import 'package:api_fox/component/parameter_field.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/endpoint.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:get_x_master/get_x_master.dart';

class ApiContent extends StatefulWidget {
  const ApiContent({super.key});

  @override
  State<ApiContent> createState() => _ApiContentState();
}

class _ApiContentState extends State<ApiContent> {
  final openApiController = Get.find<OpenApiController>();

  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    var endpoint = openApiController.selectedEndpoint.value!;
    ensureValidTab(endpoint);
    return Padding(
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
          tabs(endpoint),
          Column(
            spacing: 8,
            children: endpoint.parameters
                .where((item) {
                  switch (_tabIndex) {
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
        ],
      ),
    );
  }

  Widget tabs(Endpoint endpoint) {
    return Row(
      spacing: 8,
      children: [
        if (containPathParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _tabIndex = 0),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _tabIndex == 0 ? Colors.blue : Colors.white30,
                    width: _tabIndex == 0 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Path Parameters',
                  style: TextStyle(
                    color: _tabIndex == 0 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containQueryParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _tabIndex = 1),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _tabIndex == 1 ? Colors.blue : Colors.white30,
                    width: _tabIndex == 1 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Query Parameters',
                  style: TextStyle(
                    color: _tabIndex == 1 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containHeaderParam(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _tabIndex = 2),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _tabIndex == 2 ? Colors.blue : Colors.white30,
                    width: _tabIndex == 2 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Headers',
                  style: TextStyle(
                    color: _tabIndex == 2 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containBody(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _tabIndex = 3),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _tabIndex == 3 ? Colors.blue : Colors.white30,
                    width: _tabIndex == 3 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Body',
                  style: TextStyle(
                    color: _tabIndex == 3 ? Colors.white : Colors.white30,
                  ),
                ),
              ),
            ),
          ),
        if (containSecurity(endpoint))
          InkWell(
            mouseCursor: SystemMouseCursors.click,
            onTap: () => setState(() => _tabIndex = 4),
            child: Container(
              width: 130,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _tabIndex == 4 ? Colors.blue : Colors.white30,
                    width: _tabIndex == 4 ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Authorization',
                  style: TextStyle(
                    color: _tabIndex == 4 ? Colors.white : Colors.white30,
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

    if (!availableTabs.contains(_tabIndex)) {
      _tabIndex = availableTabs.first;
    }
  }
}

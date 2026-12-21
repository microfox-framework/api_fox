import 'package:api_fox/component/method.dart';
import 'package:api_fox/controller/openapi_controller.dart';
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
          Row(
            spacing: 8,
            children: [
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () => setState(() => _tabIndex = 0),
                child: Container(
                  width: 130,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _tabIndex == 0 ? Colors.blue : Colors.white24, width: _tabIndex == 0 ? 3 : 1),
                    ),
                  ),
                  child: Center(child: Text('Path Parameters')),
                ),
              ),
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () => setState(() => _tabIndex = 1),
                child: Container(
                  width: 130,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _tabIndex == 1 ? Colors.blue : Colors.white24, width: _tabIndex == 1 ? 3 : 1),
                    ),
                  ),
                  child: Center(child: Text('Query Parameters')),
                ),
              ),
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () => setState(() => _tabIndex = 2),
                child: Container(
                  width: 130,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _tabIndex == 2 ? Colors.blue : Colors.white24, width: _tabIndex == 2 ? 3 : 1),
                    ),
                  ),
                  child: Center(child: Text('Headers')),
                ),
              ),
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () => setState(() => _tabIndex = 3),
                child: Container(
                  width: 130,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _tabIndex == 3 ? Colors.blue : Colors.white24, width: _tabIndex == 3 ? 3 : 1),
                    ),
                  ),
                  child: Center(child: Text('Body')),
                ),
              ),
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () => setState(() => _tabIndex = 4),
                child: Container(
                  width: 130,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _tabIndex == 4 ? Colors.blue : Colors.white24, width: _tabIndex == 4 ? 3 : 1),
                    ),
                  ),
                  child: Center(child: Text('Authorization')),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}

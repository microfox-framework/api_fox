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
            style: TextStyle(fontSize: 18,fontFamily: 'Roboto',fontWeight: FontWeight.w700),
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
            style: TextStyle(fontSize: 18,fontFamily: 'Roboto',fontWeight: FontWeight.w700),
          ),
          Row(
            spacing: 12,
            children: [
              Method(method: endpoint.method, selected: false),
              Text(
                endpoint.path,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          OutlinedButton(
            onPressed: () {},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Icon(Icons.lock, size: 14),
                Text('oauth security'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

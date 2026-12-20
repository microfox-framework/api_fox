import 'package:api_fox/component/side_menu.dart';
import 'package:api_fox/controller/swagger_controller.dart';
import 'package:api_fox/page/content/api_content.dart';
import 'package:api_fox/page/content/info_content.dart';
import 'package:get_x_master/get_x_master.dart';

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});

  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  final swaggerController = Get.find<SwaggerController>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SideMenu(),
          Obx(
            () => Expanded(
              child: swaggerController.selectedEndpoint.value == null
                  ? InfoContent()
                  : ApiContent(),
            ),
          ),
        ],
      ),
    );
  }
}

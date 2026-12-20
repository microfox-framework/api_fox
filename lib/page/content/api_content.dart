import 'package:api_fox/controller/swagger_controller.dart';
import 'package:get_x_master/get_x_master.dart';

class ApiContent extends StatefulWidget {
  const ApiContent({super.key});

  @override
  State<ApiContent> createState() => _ApiContentState();
}

class _ApiContentState extends State<ApiContent> {
  final swaggerController = Get.find<SwaggerController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Text(swaggerController.selectedEndpoint.value!.path),
    );
  }
}

import 'package:api_fox/component/key_value.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:get_x_master/get_x_master.dart';

class InfoContent extends StatefulWidget {
  const InfoContent({super.key});

  @override
  State<InfoContent> createState() => _InfoContentState();
}

class _InfoContentState extends State<InfoContent> {
  final swaggerController = Get.find<OpenApiController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(56.0),
      child: Obx(
        () {
          final info = swaggerController.apiInfo.value;

          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 12,
                children: [
                  Text(
                    info.title,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    info.version,
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
              SizedBox(height: 22),
              KeyValue(k: 'Email', v: info.contacts['email'] ?? ''),
              SizedBox(height: 8),
              KeyValue(k: 'License', v: info.licence['url'] ?? ''),
              SizedBox(height: 8),
              KeyValue(k: 'Term Of Service', v: info.termsOfService ?? ''),
              SizedBox(height: 8),
              // Expanded(
              //   child: MarkdownWidget(
              //     data: info.description,
              //     config: MarkdownConfig(
              //       configs: [
              //         PConfig(
              //           textStyle: TextStyle(
              //             fontSize: 14,
              //             color: Colors.grey,
              //             fontFamily: 'Roboto',
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          );
        },
      ),
    );
  }
}

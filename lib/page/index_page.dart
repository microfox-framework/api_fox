import 'package:api_fox/component/side_menu.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/page/content/api_content.dart';
import 'package:api_fox/page/content/info_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final swaggerController = Get.find<OpenApiController>();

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

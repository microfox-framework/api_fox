import 'package:api_fox/component/side_menu.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/page/content/api_page.dart';
import 'package:api_fox/page/content/authentication_page.dart';
import 'package:api_fox/page/content/info_page.dart';
import 'package:api_fox/page/content/servers_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final _openApiController = Get.find<OpenApiController>();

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
              child: switch (_openApiController.pageIndex.value) {
                -3 => InfoPage(),
                -2 => ServersPage(),
                -1 => AuthenticationPage(),
                _ => ApiPage(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

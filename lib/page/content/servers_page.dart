import 'package:api_fox/controller/openapi_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ServersPage extends StatefulWidget {
  const ServersPage({super.key});

  @override
  State<ServersPage> createState() => _ServersPageState();
}

class _ServersPageState extends State<ServersPage> {
  final _openApiController = Get.find<OpenApiController>();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              'API Server',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.bold,
              ),
            ),
            RadioGroup<String>(
              groupValue: _openApiController.servers.first,
              onChanged: (e) => _openApiController.selectedServer.value = e!,
              child: Column(
                children: _openApiController.servers.map((e) => RadioListTile<String>(value: e, title: Text(e), dense: true, activeColor: Colors.orange)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

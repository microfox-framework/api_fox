import 'package:api_fox/component/input_decoration.dart';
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
  final _customServerController = TextEditingController();

  @override
  void dispose() {
    _customServerController.dispose();
    super.dispose();
  }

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
            Text(
              'Select a server from the OpenAPI document or add a custom base URL.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Obx(() {
              final list = _openApiController.servers;
              final selected = _openApiController.selectedServer.value;
              if (list.isEmpty) {
                return Text(
                  'No servers available.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                );
              }
              return Column(
                children: list.map((url) {
                  final isSelected = selected == url;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Radio<String>(
                      value: url,
                      groupValue: selected,
                      activeColor: Colors.orange,
                      onChanged: (v) {
                        if (v == null) return;
                        _openApiController.selectedServer.value = v;
                        _openApiController.baseUrlController.text = v;
                      },
                    ),
                    title: Text(
                      url,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 13,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                    trailing: list.length > 1
                        ? IconButton(
                            icon: Icon(Icons.close, size: 16, color: Colors.white38),
                            tooltip: 'Remove',
                            onPressed: () => _openApiController.removeServer(url),
                          )
                        : null,
                    onTap: () {
                      _openApiController.selectedServer.value = url;
                      _openApiController.baseUrlController.text = url;
                    },
                  );
                }).toList(),
              );
            }),
            Divider(color: Colors.white24),
            Text(
              'Add custom server',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: TextField(
                    controller: _customServerController,
                    style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 13),
                    decoration: fieldDecoration().copyWith(
                      hintText: 'https://api.example.com',
                      hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                    ),
                    onSubmitted: (_) => _addCustom(),
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: _addCustom,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(99, 102, 241, 1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: Text('Add', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addCustom() {
    final url = _customServerController.text.trim();
    if (url.isEmpty) return;
    _openApiController.addCustomServer(url);
    _customServerController.clear();
  }
}

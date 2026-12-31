import 'package:api_fox/component/method.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/tag_info.dart';
import 'package:api_fox/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class SideMenu extends StatefulWidget {
  const SideMenu({super.key});

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  final openApiController = Get.find<OpenApiController>();
  bool onHover = false;
  int hoverIndex = -1;
  int selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 340,
      shape: LinearBorder(),
      child: Obx(() {
        if (openApiController.endpoints.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => Get.toNamed('/dashboard'),
                child: DrawerHeader(
                  child: Row(
                    spacing: 8,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Image.asset('assets/images/microfox.png'),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'ApiFox',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Audiowide',
                            ),
                          ),
                          Text(
                            'API Documentation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'NotoSans',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ExcludeFocus(
              child: ListTile(
                selected: isSelected(-3, null),
                focusColor: Colors.white24,
                selectedTileColor: Colors.white10,
                dense: true,
                enableFeedback: false,
                onTap: () {
                  setState(() => selectedIndex = -3);
                  openApiController.selectedEndpoint.value = null;
                },
                shape: Border(
                  left: isSelected(-3, null) ? BorderSide(color: Colors.white, width: 5) : BorderSide(),
                ),
                leading: Icon(LucideIcons.book, color: selectedIndex == -3 ? Colors.orange : Colors.white54, size: 20),
                title: Text(
                  openApiController.apiInfo.value!.title,
                  style: TextStyle(
                    color: isSelected(-3, null) ? Colors.white : Colors.grey,
                    fontFamily: 'cairo',
                  ),
                ),
              ),
            ),
            ExcludeFocus(
              child: ListTile(
                selected: isSelected(-2, null),
                focusColor: Colors.white24,
                selectedTileColor: Colors.white10,
                dense: true,
                enableFeedback: false,
                onTap: () {
                  setState(() => selectedIndex = -2);
                  openApiController.selectedEndpoint.value = null;
                },
                shape: Border(
                  left: isSelected(-2, null) ? BorderSide(color: Colors.white, width: 5) : BorderSide(),
                ),
                leading: Icon(LucideIcons.server, color: selectedIndex == -2 ? Colors.orange : Colors.white54, size: 20),
                title: Text(
                  'API Servers',
                  style: TextStyle(
                    color: isSelected(-2, null) ? Colors.white : Colors.grey,
                    fontFamily: 'cairo',
                  ),
                ),
              ),
            ),
            ExcludeFocus(
              child: ListTile(
                selected: isSelected(-1, null),
                focusColor: Colors.white24,
                selectedTileColor: Colors.white10,
                dense: true,
                enableFeedback: false,
                onTap: () {
                  setState(() => selectedIndex = -1);
                  openApiController.selectedEndpoint.value = null;
                },
                shape: Border(
                  left: isSelected(-1, null) ? BorderSide(color: Colors.white, width: 5) : BorderSide(),
                ),
                leading: Icon(LucideIcons.key, color: selectedIndex == -1 ? Colors.orange : Colors.white54, size: 20),
                title: Text(
                  'Authentication',
                  style: TextStyle(
                    color: isSelected(-1, null) ? Colors.white : Colors.grey,
                    fontFamily: 'cairo',
                  ),
                ),
              ),
            ),
            Divider(),
            ...List.generate(
              openApiController.tags.length,
              (index) {
                var tag = openApiController.tags[index];
                return ExcludeFocus(
                  child: ExpansionTile(
                    title: Text(
                      tag.name.toUpperCase(),
                      style: TextStyle(fontFamily: 'cairo', fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    children: [
                      ...List.generate(
                        openApiController.endpoints
                            .where(
                              (item) => item.tags.any(
                                (i) => i.equalIgnoreCase(tag.name),
                              ),
                            )
                            .length,
                        (index) {
                          final ep = openApiController.endpoints
                              .where(
                                (item) => item.tags.any(
                                  (i) => i.equalIgnoreCase(tag.name),
                                ),
                              )
                              .toList()[index];
                          return ListTile(
                            selected: isSelected(index, tag),
                            focusColor: Colors.white24,
                            selectedTileColor: Colors.white10,
                            onTap: () {
                              setState(() => selectedIndex = index);
                              openApiController.selectedEndpoint.value = ep;
                              openApiController.selectedTag.value = tag;
                              openApiController.fillExampleValues(ep);
                            },
                            shape: Border(
                              left: isSelected(index, tag)
                                  ? BorderSide(
                                      color: getColor(
                                        ep.method,
                                      ),
                                      width: 5,
                                    )
                                  : BorderSide(),
                            ),
                            leading: Method(
                              method: ep.method,
                              selected: isSelected(index, tag),
                            ),
                            title: Text(
                              ep.path,
                              style: TextStyle(
                                color: isSelected(index, tag) ? Colors.white : Colors.grey,
                                fontSize: 12,
                                fontFamily: 'IBMPlexMono',
                                fontWeight: FontWeight.w100,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  bool isSelected(int index, TagInfo? tag) {
    if (tag == null && selectedIndex == index) {
      return true;
    } else {
      return selectedIndex == index && openApiController.selectedTag.value == tag;
    }
  }
}

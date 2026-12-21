import 'package:api_fox/component/method.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:get_x_master/get_x_master.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

class SideMenu extends StatefulWidget {
  const SideMenu({super.key});

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  final swaggerController = Get.find<OpenApiController>();
  bool onHover = false;
  int hoverIndex = -1;
  int selectedIndex = -1;
  String? expandedTag;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 340,
      shape: LinearBorder(),
      child: Obx(() {
        if (swaggerController.endpoints.isEmpty) {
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
            ListTile(
              selected: isSelected(-1),
              focusColor: Colors.white24,
              selectedTileColor: Colors.white10,
              onTap: () {
                setState(() => selectedIndex = -1);
                swaggerController.selectedEndpoint.value = null;
              },
              shape: Border(
                left: isSelected(-1)
                    ? BorderSide(color: Colors.white, width: 5)
                    : BorderSide(),
              ),
              leading: Icon(LucideIcons.book),
              title: Text(
                swaggerController.apiInfo.value!.title,
                style: TextStyle(
                  color: isSelected(-1) ? Colors.white : Colors.grey,
                  fontFamily: 'cairo',
                ),
              ),
            ),
            Divider(),
            ...List.generate(swaggerController.endpoints.length, (index) {
              final ep = swaggerController.endpoints[index];
              return ListTile(
                selected: isSelected(index),
                focusColor: Colors.white24,
                selectedTileColor: Colors.white10,
                onTap: () {
                  setState(() => selectedIndex = index);
                  swaggerController.selectedEndpoint.value = ep;
                },
                shape: Border(
                  left: isSelected(index)
                      ? BorderSide(
                          color: getColor(
                            swaggerController.endpoints[index].method,
                          ),
                          width: 5,
                        )
                      : BorderSide(),
                ),
                leading: Method(
                  method: swaggerController.endpoints[index].method,
                  selected: isSelected(index),
                ),
                title: Text(
                  ep.path,
                  style: TextStyle(
                    color: isSelected(index) ? Colors.white : Colors.grey,
                    fontSize: 12,
                    fontFamily: 'IBMPlexMono',
                    fontWeight: FontWeight.w100,
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  bool isSelected(int index) => selectedIndex == index;
}

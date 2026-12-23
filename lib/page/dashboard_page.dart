import 'package:api_fox/service_information.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  bool onHover = false;
  int hoverIndex = -1;

  final List<ServiceInformation> serviceInfos = [];

  @override
  void initState() {
    var s1 = ServiceInformation('ثنا', 'سامانه احراز هویت', null, true);
    var s2 = ServiceInformation(
      'سیاح',
      'سامانه یکپارچه احراز مشتریان',
      null,
      true,
    );
    var s3 = ServiceInformation(
      'سمات',
      'سامانه متمرکز الکترونیکی اوراق بهادار',
      null,
      true,
    );
    var s4 = ServiceInformation('صورت حساب', 'سامانه صورتحساب', null, true);
    var s5 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s6 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s7 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s8 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s9 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s10 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s11 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s12 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    var s13 = ServiceInformation(
      'تقسیمات کشوری',
      'سامانه تقسیمات کشوری',
      null,
      true,
    );
    serviceInfos.add(s1);
    serviceInfos.add(s2);
    serviceInfos.add(s3);
    serviceInfos.add(s4);
    serviceInfos.add(s5);
    serviceInfos.add(s6);
    serviceInfos.add(s7);
    serviceInfos.add(s8);
    serviceInfos.add(s9);
    serviceInfos.add(s10);
    serviceInfos.add(s11);
    serviceInfos.add(s12);
    serviceInfos.add(s13);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GridView.builder(
          itemCount: serviceInfos.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 4 / 2.2,
          ),
          padding: EdgeInsets.all(80),
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onHover: (e) => setState(() {
                  onHover = true;
                  hoverIndex = index;
                }),
                onExit: (e) => setState(() {
                  onHover = false;
                  hoverIndex = -1;
                }),
                child: GestureDetector(
                  onTap: () => Get.toNamed('/api'),
                  child: AnimatedContainer(
                    width: 200,
                    height: 80,
                    duration: Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: (onHover && hoverIndex == index)
                            ? Colors.blue
                            : Colors.grey,
                      ),
                      color: (onHover && hoverIndex == index)
                          ? Colors.lightBlue
                          : Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(26.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 22,
                        children: [
                          Text(
                            serviceInfos[index].name,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: (onHover && hoverIndex == index)
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          Text(
                            serviceInfos[index].description,
                            style: TextStyle(
                              fontSize: 14,
                              color: (onHover && hoverIndex == index)
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

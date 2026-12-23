import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/page/api_page.dart';
import 'package:api_fox/page/dashboard_page.dart';
import 'package:api_fox/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final swaggerController = Get.put(OpenApiController());
  swaggerController.fetchSwaggerJson();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ApiFox',
      locale: const Locale('en', 'US'),
      supportedLocales: const [Locale('en', 'US'), Locale('fa', 'IR')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
      ],
      showSemanticsDebugger: false,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.dark(), useMaterial3: false),
      navigatorKey: navigatorKey,
      initialRoute: '/api',
      getPages: [
        GetPage(
          name: '/dashboard',
          page: () => Dashboard(),
          transitionDuration: Duration.zero,
        ),
        GetPage(
          name: '/api',
          page: () => ApiPage(),
          transitionDuration: Duration.zero,
        ),
      ],
    );
  }
}

import 'package:api_fox/component/key_value.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:get/get.dart';

class InfoContent extends StatefulWidget {
  const InfoContent({super.key});

  @override
  State<InfoContent> createState() => _InfoContentState();
}

class _InfoContentState extends State<InfoContent> {
  final swaggerController = Get.find<OpenApiController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              KeyValue(k: 'Term Of Service', v: info.termsOfService),
              SizedBox(height: 8),
              Expanded(
                child: Markdown(
                  data: info.description,
                  styleSheetTheme: MarkdownStyleSheetBaseTheme.platform,
                  styleSheet: MarkdownStyleSheet(
                    p: theme.textTheme.bodyMedium,
                    h1: theme.textTheme.headlineMedium,
                    h2: theme.textTheme.headlineSmall,
                    h3: theme.textTheme.titleLarge,
                    h4: theme.textTheme.titleMedium,
                    h5: theme.textTheme.titleSmall,
                    h6: theme.textTheme.labelLarge,
                    strong: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    em: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                    code: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                    blockquote: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    blockquotePadding: const EdgeInsets.all(12),
                    blockquoteDecoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainer,
                      border: Border(
                        left: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 3,
                        ),
                      ),
                    ),
                    a: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                    listBullet: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

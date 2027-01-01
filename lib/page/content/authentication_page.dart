import 'package:api_fox/component/auth_field.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/auth_type.dart';
import 'package:api_fox/model/security_scheme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthenticationPage extends StatefulWidget {
  const AuthenticationPage({super.key});

  @override
  State<AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<AuthenticationPage> {
  final _openApiController = Get.find<OpenApiController>();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              'Authentication',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Enable one or more mechanisms (e.g. Bearer + API Key). All enabled ones are sent on every request.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),

            // OpenAPI-defined schemes (multi-select)
            Obx(() {
              final schemes = _openApiController.securitySchemes;
              if (schemes.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    'From OpenAPI (toggle to combine)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: schemes.map((s) => _schemeChip(s)).toList(),
                  ),
                  if (_openApiController.defaultSecurityNames.isNotEmpty)
                    Text(
                      'Default security (AND): ${_openApiController.defaultSecurityNames.join(' + ')}',
                      style: TextStyle(fontSize: 11, color: Colors.orangeAccent),
                    ),
                  Divider(color: Colors.white24),
                ],
              );
            }),

            // Multi-select auth types
            Text(
              'Enabled mechanisms',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white70),
            ),
            Obx(() {
              final enabled = _openApiController.auth.enabledTypes;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in [
                    AuthType.basic,
                    AuthType.bearer,
                    AuthType.apiKey,
                    AuthType.oauth2,
                  ])
                    FilterChip(
                      label: Text(t.label, style: TextStyle(fontSize: 12)),
                      selected: enabled.contains(t),
                      selectedColor: Color.fromRGBO(99, 102, 241, 0.45),
                      checkmarkColor: Colors.white,
                      backgroundColor: Color.fromRGBO(34, 40, 40, 255),
                      labelStyle: TextStyle(color: enabled.contains(t) ? Colors.white : Colors.white70),
                      side: BorderSide(color: enabled.contains(t) ? Colors.indigoAccent : Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      onSelected: (_) {
                        _openApiController.auth.toggle(t);
                        // Manual toggle → not bound only to scheme chips
                      },
                    ),
                  FilterChip(
                    label: Text('No Auth', style: TextStyle(fontSize: 12)),
                    selected: enabled.isEmpty,
                    selectedColor: Color.fromRGBO(80, 80, 80, 0.5),
                    backgroundColor: Color.fromRGBO(34, 40, 40, 255),
                    labelStyle: TextStyle(color: enabled.isEmpty ? Colors.white : Colors.white70),
                    side: BorderSide(color: enabled.isEmpty ? Colors.white54 : Colors.white24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    onSelected: (_) {
                      _openApiController.auth.enabledTypes.clear();
                      _openApiController.auth.enabledTypes.refresh();
                      _openApiController.clearSecuritySchemeSelection();
                    },
                  ),
                ],
              );
            }),

            // Credential forms for each enabled type
            Obx(() {
              final auth = _openApiController.auth;
              final enabled = auth.enabledTypes.toList();
              if (enabled.isEmpty) {
                return Text(
                  'No authentication will be sent.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  for (final type in enabled) ...[
                    Divider(color: Colors.white12),
                    Text(
                      type.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    _fieldsFor(type),
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _fieldsFor(AuthType type) {
    final auth = _openApiController.auth;
    switch (type) {
      case AuthType.basic:
        return Column(
          spacing: 8,
          children: [
            AuthField(label: 'Username', controller: auth.username),
            AuthField(label: 'Password', controller: auth.password, obscure: true),
          ],
        );
      case AuthType.bearer:
        return AuthField(label: 'Token', controller: auth.bearerToken);
      case AuthType.apiKey:
        return Column(
          spacing: 8,
          children: [
            AuthField(label: 'Key', controller: auth.apiKeyName),
            AuthField(label: 'Value', controller: auth.apiKeyValue),
            Row(
              spacing: 8,
              children: [
                Text('Add to', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Obx(
                  () => DropdownButton<String>(
                    value: auth.apiKeyIn.value,
                    dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                    style: TextStyle(
                      fontFamily: 'cairo',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'header', child: Text('Header')),
                      DropdownMenuItem(value: 'query', child: Text('Query Params')),
                    ],
                    onChanged: (v) {
                      if (v != null) auth.apiKeyIn.value = v;
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      case AuthType.oauth2:
        return Column(
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Text('Grant Type', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Obx(
                  () => DropdownButton<String>(
                    value: auth.grantType.value,
                    dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                    style: TextStyle(
                      fontFamily: 'cairo',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'client_credentials', child: Text('Client Credentials')),
                      DropdownMenuItem(value: 'password', child: Text('Password')),
                    ],
                    onChanged: (v) {
                      if (v != null) auth.grantType.value = v;
                    },
                  ),
                ),
              ],
            ),
            AuthField(label: 'Token URL', controller: auth.tokenUrl),
            AuthField(label: 'Client ID', controller: auth.clientId),
            AuthField(label: 'Client Secret', controller: auth.clientSecret, obscure: true),
            AuthField(label: 'Scope', controller: auth.scope),
            AuthField(label: 'Access Token', controller: auth.accessToken),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 32,
                child: ElevatedButton(
                  onPressed: () => _openApiController.fetchOAuthToken(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(99, 102, 241, 1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: Text('Get Token', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        );
      case AuthType.none:
        return const SizedBox.shrink();
    }
  }

  Widget _schemeChip(SecurityScheme scheme) {
    return Obx(() {
      final selected = _openApiController.selectedSecuritySchemeNames.contains(scheme.name);
      final label = '${scheme.name} (${scheme.toAuthType().label})';
      return FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12, fontFamily: 'cairo')),
        selected: selected,
        selectedColor: Color.fromRGBO(99, 102, 241, 0.45),
        checkmarkColor: Colors.white,
        backgroundColor: Color.fromRGBO(34, 40, 40, 255),
        labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70),
        side: BorderSide(color: selected ? Colors.indigoAccent : Colors.white24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        onSelected: (_) => _openApiController.toggleSecurityScheme(scheme),
      );
    });
  }
}

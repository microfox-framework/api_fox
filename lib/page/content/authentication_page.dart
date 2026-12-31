import 'package:api_fox/component/auth_field.dart';
import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/auth_type.dart';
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
            Row(
              spacing: 8,
              children: [
                Text('Type', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Container(
                  height: 34,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    border: BoxBorder.all(color: Colors.white10),
                    color: Color.fromRGBO(34, 40, 40, 255),
                  ),
                  child: Obx(
                    () => DropdownButtonHideUnderline(
                      child: DropdownButton<AuthType>(
                        value: _openApiController.auth.authType.value,
                        dropdownColor: Color.fromRGBO(34, 40, 40, 255),
                        style: TextStyle(
                          fontFamily: 'cairo',
                          fontSize: 13,
                          color: Colors.white,
                        ),
                        items: AuthType.values
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.label),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            _openApiController.auth.authType.value = v;
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Obx(() {
              final auth = _openApiController.auth;
              switch (auth.authType.value) {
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
                  return Text(
                    'No authentication required.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  );
              }
            }),
          ],
        ),
      ),
    );
  }
}

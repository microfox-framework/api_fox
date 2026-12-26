import 'dart:convert';

import 'package:api_fox/model/auth_type.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthConfig {
  final authType = AuthType.none.obs;

  // Basic
  final username = TextEditingController(text: 'admin');
  final password = TextEditingController(text: 'password');

  // Bearer
  final bearerToken = TextEditingController(
    text: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.example',
  );

  // API Key
  final apiKeyName = TextEditingController(text: 'X-API-Key');
  final apiKeyValue = TextEditingController(text: 'your-api-key-here');
  final apiKeyIn = 'header'.obs; // header | query

  // OAuth2
  final clientId = TextEditingController(text: 'client_id');
  final clientSecret = TextEditingController(text: 'client_secret');
  final tokenUrl =
      TextEditingController(text: 'http://127.0.0.1:9090/oauth/token');
  final scope = TextEditingController(text: 'read write');
  final accessToken = TextEditingController(text: '');
  final grantType = 'client_credentials'.obs;

  Map<String, String> buildHeaders() {
    final headers = <String, String>{};
    switch (authType.value) {
      case AuthType.basic:
        final credentials =
            base64Encode(utf8.encode('${username.text}:${password.text}'));
        headers['Authorization'] = 'Basic $credentials';
        break;
      case AuthType.bearer:
        if (bearerToken.text.isNotEmpty) {
          headers['Authorization'] = 'Bearer ${bearerToken.text}';
        }
        break;
      case AuthType.apiKey:
        if (apiKeyIn.value == 'header' && apiKeyName.text.isNotEmpty) {
          headers[apiKeyName.text] = apiKeyValue.text;
        }
        break;
      case AuthType.oauth2:
        if (accessToken.text.isNotEmpty) {
          headers['Authorization'] = 'Bearer ${accessToken.text}';
        }
        break;
      case AuthType.none:
        break;
    }
    return headers;
  }

  Map<String, String> buildQueryParams() {
    if (authType.value == AuthType.apiKey &&
        apiKeyIn.value == 'query' &&
        apiKeyName.text.isNotEmpty) {
      return {apiKeyName.text: apiKeyValue.text};
    }
    return {};
  }

  Map<String, String> oauthTokenBody() {
    return {
      'grant_type': grantType.value,
      'client_id': clientId.text,
      'client_secret': clientSecret.text,
      'scope': scope.text,
    };
  }

  void dispose() {
    username.dispose();
    password.dispose();
    bearerToken.dispose();
    apiKeyName.dispose();
    apiKeyValue.dispose();
    clientId.dispose();
    clientSecret.dispose();
    tokenUrl.dispose();
    scope.dispose();
    accessToken.dispose();
  }
}

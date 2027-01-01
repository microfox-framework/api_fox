import 'dart:convert';

import 'package:api_fox/model/auth_type.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthConfig {
  /// Multiple auth mechanisms can be active at once (e.g. Bearer + API Key).
  final enabledTypes = <AuthType>{}.obs;

  // Basic
  final username = TextEditingController(text: 'admin');
  final password = TextEditingController(text: 'password');

  // Bearer
  final bearerToken = TextEditingController(text: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.example');

  // API Key
  final apiKeyName = TextEditingController(text: 'X-API-Key');
  final apiKeyValue = TextEditingController(text: 'your-api-key-here');
  final apiKeyIn = 'header'.obs; // header | query

  // OAuth2
  final clientId = TextEditingController(text: 'client_id');
  final clientSecret = TextEditingController(text: 'client_secret');
  final tokenUrl = TextEditingController(text: 'http://127.0.0.1:9090/oauth/token');
  final scope = TextEditingController(text: 'read write');
  final accessToken = TextEditingController(text: '');
  final grantType = 'client_credentials'.obs;

  bool isEnabled(AuthType type) => enabledTypes.contains(type);

  void enable(AuthType type) {
    if (type == AuthType.none) {
      enabledTypes.clear();
      return;
    }
    enabledTypes.add(type);
    enabledTypes.refresh();
  }

  void disable(AuthType type) {
    enabledTypes.remove(type);
    enabledTypes.refresh();
  }

  void toggle(AuthType type) {
    if (type == AuthType.none) {
      enabledTypes.clear();
      enabledTypes.refresh();
      return;
    }
    if (enabledTypes.contains(type)) {
      enabledTypes.remove(type);
    } else {
      enabledTypes.add(type);
    }
    enabledTypes.refresh();
  }

  void setEnabled(Iterable<AuthType> types) {
    enabledTypes
      ..clear()
      ..addAll(types.where((t) => t != AuthType.none));
    enabledTypes.refresh();
  }

  /// True when no auth mechanism is active.
  bool get isNone => enabledTypes.isEmpty;

  Map<String, String> buildHeaders() {
    final headers = <String, String>{};

    // API Key in header (can combine with anything)
    if (isEnabled(AuthType.apiKey) &&
        apiKeyIn.value == 'header' &&
        apiKeyName.text.isNotEmpty) {
      headers[apiKeyName.text] = apiKeyValue.text;
    }

    // Authorization: prefer oauth2 > bearer > basic if several are enabled
    if (isEnabled(AuthType.oauth2) && accessToken.text.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${accessToken.text}';
    } else if (isEnabled(AuthType.bearer) && bearerToken.text.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${bearerToken.text}';
    } else if (isEnabled(AuthType.basic)) {
      final credentials = base64Encode(utf8.encode('${username.text}:${password.text}'));
      headers['Authorization'] = 'Basic $credentials';
    }

    return headers;
  }

  Map<String, String> buildQueryParams() {
    if (isEnabled(AuthType.apiKey) &&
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

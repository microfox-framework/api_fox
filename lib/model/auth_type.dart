enum AuthType {
  none,
  basic,
  bearer,
  apiKey,
  oauth2;

  String get label {
    switch (this) {
      case AuthType.none:
        return 'No Auth';
      case AuthType.basic:
        return 'Basic Auth';
      case AuthType.bearer:
        return 'Bearer Token';
      case AuthType.apiKey:
        return 'API Key';
      case AuthType.oauth2:
        return 'OAuth 2.0';
    }
  }
}

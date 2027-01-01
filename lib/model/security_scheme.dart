import 'package:api_fox/model/auth_type.dart';

/// Parsed OpenAPI security scheme (components.securitySchemes).
class SecurityScheme {
  final String name;
  final String type; // apiKey, http, oauth2, openIdConnect
  final String? scheme; // basic, bearer, ...
  final String? bearerFormat;
  final String? apiKeyName;
  final String? apiKeyIn; // header | query | cookie
  final String? description;
  final String? tokenUrl;
  final List<String> scopes;

  SecurityScheme({
    required this.name,
    required this.type,
    this.scheme,
    this.bearerFormat,
    this.apiKeyName,
    this.apiKeyIn,
    this.description,
    this.tokenUrl,
    this.scopes = const [],
  });

  AuthType toAuthType() {
    switch (type.toLowerCase()) {
      case 'http':
        final s = (scheme ?? '').toLowerCase();
        if (s == 'basic') return AuthType.basic;
        if (s == 'bearer') return AuthType.bearer;
        return AuthType.bearer;
      case 'apikey':
        return AuthType.apiKey;
      case 'oauth2':
      case 'openidconnect':
        return AuthType.oauth2;
      default:
        return AuthType.none;
    }
  }

  factory SecurityScheme.fromMap(String name, Map<String, dynamic> map) {
    String? tokenUrl;
    final flows = map['flows'];
    if (flows is Map) {
      for (final key in ['clientCredentials', 'password', 'authorizationCode', 'implicit']) {
        final flow = flows[key];
        if (flow is Map && flow['tokenUrl'] != null) {
          tokenUrl = flow['tokenUrl'].toString();
          break;
        }
      }
    }

    List<String> scopes = [];
    if (flows is Map) {
      for (final flow in flows.values) {
        if (flow is Map && flow['scopes'] is Map) {
          scopes = (flow['scopes'] as Map).keys.map((e) => e.toString()).toList();
          break;
        }
      }
    }

    return SecurityScheme(
      name: name,
      type: map['type']?.toString() ?? '',
      scheme: map['scheme']?.toString(),
      bearerFormat: map['bearerFormat']?.toString(),
      apiKeyName: map['name']?.toString(),
      apiKeyIn: map['in']?.toString(),
      description: map['description']?.toString(),
      tokenUrl: tokenUrl,
      scopes: scopes,
    );
  }
}

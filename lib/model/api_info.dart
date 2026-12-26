class ApiInfo {
  final String description;
  final String version;
  final String title;
  final String termsOfService;
  final Map<String, String> contacts;
  final Map<String, String> licence;

  ApiInfo(
    this.description,
    this.version,
    this.title,
    this.termsOfService,
    this.contacts,
    this.licence,
  );

  factory ApiInfo.fromJson(Map<String, dynamic> json) {
    return ApiInfo(
      json['description']?.toString() ?? '',
      json['version']?.toString() ?? '',
      json['title']?.toString() ?? '',
      json['termsOfService']?.toString() ?? '',
      (json['contact'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          {},
      (json['license'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          {},
    );
  }
}

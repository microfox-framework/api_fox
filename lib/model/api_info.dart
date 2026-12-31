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

  factory ApiInfo.fromJson(Map<String, dynamic> map) {
    var description = map['description']?.toString() ?? '';
    var version = map['version']?.toString() ?? '';
    var title = map['title']?.toString() ?? '';
    var termsOfService = map['termsOfService']?.toString() ?? '';
    var contact = Map<String,String>.from(map['contact'] ?? <String,String>{});
    var license = Map<String,String>.from(map['license'] ?? <String,String>{}) ;

    return ApiInfo(
      description,
      version,
      title,
      termsOfService,
      contact,
      license,
    );
  }
}

class TagInfo {
  final String name;
  final String description;
  final Map<String, String>? externalDocs;

  new({
    required this.name,
    required this.description,
    required this.externalDocs,
  });

  factory TagInfo.fromMap(Map<String, dynamic> map) {
    var name = map['name'];
    var description = map['description'] ?? '';
    // var externalDocs = map['externalDocs'];

    return TagInfo(
      name: name,
      description: description,
      externalDocs: null,
    );
  }
}

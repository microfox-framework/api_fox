enum BodyContentType {
  json,
  xml,
  formUrlEncoded;

  String get label {
    switch (this) {
      case BodyContentType.json:
        return 'JSON';
      case BodyContentType.xml:
        return 'XML';
      case BodyContentType.formUrlEncoded:
        return 'x-www-form-urlencoded';
    }
  }

  String get mediaType {
    switch (this) {
      case BodyContentType.json:
        return 'application/json';
      case BodyContentType.xml:
        return 'application/xml';
      case BodyContentType.formUrlEncoded:
        return 'application/x-www-form-urlencoded';
    }
  }

  bool get isEditor {
    return this == BodyContentType.json || this == BodyContentType.xml;
  }
}

enum BodyContentType {
  json,
  xml,
  formUrlEncoded,
  textPlain,
  multipartFormData,
  octetStream;

  String get label {
    switch (this) {
      case BodyContentType.json:
        return 'JSON';
      case BodyContentType.xml:
        return 'XML';
      case BodyContentType.formUrlEncoded:
        return 'x-www-form-urlencoded';
      case BodyContentType.textPlain:
        return 'text/plain';
      case BodyContentType.multipartFormData:
        return 'multipart/form-data';
      case BodyContentType.octetStream:
        return 'application/octet-stream';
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
      case BodyContentType.textPlain:
        return 'text/plain';
      case BodyContentType.multipartFormData:
        return 'multipart/form-data';
      case BodyContentType.octetStream:
        return 'application/octet-stream';
    }
  }

  bool get isEditor {
    return this == BodyContentType.json ||
        this == BodyContentType.xml ||
        this == BodyContentType.textPlain;
  }

  bool get isFormFields {
    return this == BodyContentType.formUrlEncoded ||
        this == BodyContentType.multipartFormData;
  }

  bool get isFile {
    return this == BodyContentType.octetStream ||
        this == BodyContentType.multipartFormData;
  }
}

class RequestBody {
  final Map<String, dynamic>? content;
  RequestBody({this.content});
  factory RequestBody.fromMap(Map<String, dynamic> m) {
    return RequestBody(content: m['content'] as Map<String, dynamic>?);
  }
}

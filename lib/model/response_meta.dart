import 'package:get/get.dart';

class ResponseMeta {
  final statusCode = ''.obs;
  final statusText = ''.obs;
  final responseTime = ''.obs;
  final responseSize = ''.obs;
  final isSending = false.obs;

  /// Response headers as key -> value (joined if multi-value)
  final headers = <String, String>{}.obs;

  void clear() {
    statusCode.value = '';
    statusText.value = '';
    responseTime.value = '';
    responseSize.value = '';
    headers.clear();
  }

  void apply({
    required int code,
    required String reason,
    required int elapsedMs,
    required int bytes,
    Map<String, String>? responseHeaders,
  }) {
    statusCode.value = code.toString();
    statusText.value = reason;
    responseTime.value = '$elapsedMs ms';
    if (bytes < 1024) {
      responseSize.value = '$bytes B';
    } else {
      responseSize.value = '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    headers.clear();
    if (responseHeaders != null) {
      headers.addAll(responseHeaders);
    }
  }

  void applyError(Object e) {
    statusCode.value = 'ERR';
    statusText.value = e.toString();
    headers.clear();
  }
}

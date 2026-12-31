import 'dart:convert';
import 'dart:io';

Future<String> getJsonText(
  Uri uri, {
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    headers.forEach(request.headers.set);
    final response = await request.close().timeout(const Duration(seconds: 12));
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'HTTP ${response.statusCode} while contacting ${uri.host}.',
        uri: uri,
      );
    }
    return body;
  } finally {
    client.close(force: true);
  }
}

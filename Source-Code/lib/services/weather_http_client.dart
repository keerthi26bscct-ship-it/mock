import 'weather_http_client_stub.dart'
    if (dart.library.io) 'weather_http_client_io.dart' as impl;

Future<String> getJsonText(
  Uri uri, {
  Map<String, String> headers = const {},
}) {
  return impl.getJsonText(uri, headers: headers);
}

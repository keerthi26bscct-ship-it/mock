Future<String> getJsonText(
  Uri uri, {
  Map<String, String> headers = const {},
}) {
  throw UnsupportedError(
    'Direct HTTP weather requests are configured for Android builds. Use an Android device or emulator for live API data.',
  );
}

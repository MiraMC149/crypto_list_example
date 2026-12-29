/// MODEL: what happened during one request, for the "Learn" tab to display.
class ApiCall {
  const ApiCall({
    required this.uri,
    required this.statusCode,
    required this.elapsed,
    required this.contentType,
    required this.body,
  });

  final Uri uri;
  final int statusCode;
  final Duration elapsed;
  final String contentType;
  final String body;
}

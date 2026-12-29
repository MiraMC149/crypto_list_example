/// MODEL: a failed API call, with a message that is ready to show to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  /// The server DID answer, but with a status code that means failure.
  factory ApiException.fromStatus(int statusCode) {
    final message = switch (statusCode) {
      404 => 'That address does not exist on the server.',
      429 => 'Too many requests. Wait a minute, then try again.',
      >= 400 && < 500 => 'The server rejected the request.',
      >= 500 => 'The server has a problem. Try again later.',
      _ => 'The server sent an unexpected answer.',
    };
    return ApiException(message, statusCode: statusCode);
  }

  final String message;

  /// Null when no response arrived at all (offline, timeout, unknown host).
  final int? statusCode;

  @override
  String toString() =>
      statusCode == null ? message : '$message (status $statusCode)';
}

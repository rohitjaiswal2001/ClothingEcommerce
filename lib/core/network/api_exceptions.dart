/// Providers catch these and surface [message] directly in the UI, so every
/// message here is written for end users, not developers.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException([
    super.message =
        'We couldn\'t reach the store. Check your connection and try again.',
  ]);
}

class RequestTimeoutException extends ApiException {
  const RequestTimeoutException([
    super.message = 'The request timed out. Please try again.',
  ]);
}

class ServerException extends ApiException {
  const ServerException(this.statusCode)
      : super('The store returned an error (code $statusCode). Try again in a moment.');

  final int statusCode;
}

class DataParsingException extends ApiException {
  const DataParsingException([
    super.message = 'We received an unexpected response. Please try again.',
  ]);
}

sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection to the server');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException()
    : super('Session expired, please sign in again');
}

final class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found');
}

final class BadRequestException extends ApiException {
  const BadRequestException(this.status, [String? detail])
    : super(detail ?? 'The server rejected the request ($status)');

  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status) : super('Server error ($status)');

  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}

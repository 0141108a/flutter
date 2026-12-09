import '../api/api_exception.dart';

String messageFor(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection. Check your network and try again.',
  UnauthorizedException() => 'Your session has expired. Please sign in again.',
  NotFoundException() => 'We could not find that. It may have been removed.',
  BadRequestException(:final message) => message,
  ServerException(:final status) =>
    'The server is having problems ($status). Try again in a moment.',
  BadResponseException() => 'The server sent something we could not read.',
};

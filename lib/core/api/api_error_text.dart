import 'api_exception.dart';

String apiErrorText(ApiException e) {
  return switch (e) {
    NoConnectionException() => 'No internet connection',
    ServerException(:final status) => 'Server error ($status)',
    NotFoundException() => 'Not found',
    UnauthorizedException() => 'Wrong email or password',
    RequestRejectedException(:final status) => 'Request rejected ($status)',
    BadResponseException() => 'The server sent something strange',
  };
}

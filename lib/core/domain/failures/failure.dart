import 'package:equatable/equatable.dart';

/// Base domain failure returned across all Bounded Contexts.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network connection error. Please try again.',
    super.code,
  });
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Your session has expired. Please sign in again.',
    super.code,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Requested resource was not found.',
    super.code,
  });
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Unexpected server error.',
    super.code,
  });
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred.',
    super.code,
  });
}

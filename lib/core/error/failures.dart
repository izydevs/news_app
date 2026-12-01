import 'package:equatable/equatable.dart';

/// Domain-level error returned to the presentation layer.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Check your network and try again.']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Invalid or missing GNews API key.']);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Daily request limit reached. Try again later.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not access saved articles.']);
}

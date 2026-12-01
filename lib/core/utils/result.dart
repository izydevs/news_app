import '../error/failures.dart';

/// Either a value or a [Failure]. Use a `switch` to handle both cases.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}

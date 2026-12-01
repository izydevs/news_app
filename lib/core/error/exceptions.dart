/// Thrown by the data layer. Never reaches the UI; the repository maps
/// these to [Failure]s.
class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);
  final String message;
}

/// Thrown by local storage (database) operations.
class CacheException implements Exception {
  const CacheException(this.message);
  final String message;
}

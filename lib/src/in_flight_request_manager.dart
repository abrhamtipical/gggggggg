import 'dart:async';

/// Request Deduplication Layer
/// Prevents multiple identical AI API calls if the user spams the send button.
class InFlightRequestManager<T> {
  final Map<String, Future<T>> _activeRequests = {};

  /// Checks if a request with the given [key] is already in-flight.
  /// If it is, it returns the existing Future.
  /// If not, it executes [requestAction], stores the Future, and removes it upon completion.
  Future<T> executeOrAwait(
      String key, Future<T> Function() requestAction) async {
    if (_activeRequests.containsKey(key)) {
      // Deduplication hit! Waiting for the existing request to finish.
      return await _activeRequests[key]!;
    }

    final future = requestAction();
    _activeRequests[key] = future;

    try {
      return await future;
    } finally {
      // Clean up the map once the request resolves (success or failure)
      _activeRequests.remove(key);
    }
  }
}

/// Error categories the app can show to the learner.
library;

/// What went wrong talking to PyPath AI.
enum ChatErrorType {
  rateLimited,
  quotaExceeded,
  network,
  timeout,
  server,
  badRequest,
  blocked,
  unknown,
}

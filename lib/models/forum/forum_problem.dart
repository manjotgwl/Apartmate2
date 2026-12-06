/// Why a forum action failed. Views turn this into translated text.
enum ForumProblem {
  /// Loading posts failed.
  loadFailed,

  /// Creating a post failed.
  createFailed,

  /// Marking a post resolved failed.
  resolveFailed,
}

/// Why a profile action failed. Views turn this into translated text.
enum ProfileProblem {
  /// Loading the profile failed.
  loadFailed,

  /// Saving profile changes failed.
  updateFailed,

  /// Uploading a new profile picture failed.
  avatarFailed,
}

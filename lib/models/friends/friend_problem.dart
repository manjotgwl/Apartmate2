/// Why a friend action failed. Views turn this into translated text.
enum FriendProblem {
  /// Loading requests and friends failed.
  loadFailed,

  /// Sending a friend request failed.
  sendFailed,

  /// Accepting a request failed.
  acceptFailed,

  /// Declining a request failed.
  denyFailed,
}

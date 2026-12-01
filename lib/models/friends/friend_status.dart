/// Where the user stands with another person.
enum FriendStatus {
  /// They sent the user a request that hasn't been answered.
  incoming,

  /// The user sent them a request that hasn't been answered.
  outgoing,

  /// One of them accepted the other's request.
  friends,
}

/// Where a post is in its life.
enum PostStatus {
  /// Still available.
  open,

  /// Someone has claimed it.
  reserved,

  /// Done, so it no longer shows in the forum.
  closed,
}

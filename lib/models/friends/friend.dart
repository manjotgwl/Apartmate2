import 'package:opendoor/models/friends/friend_status.dart';

/// Another person the user has a friend request or friendship with.
class Friend {
  /// The other person's user id.
  final String userId;

  /// The other person's display name.
  final String displayName;

  /// Link to the other person's profile picture, if they have one.
  final String? avatarUrl;

  /// The other person's phone number, if they gave one.
  final String? phoneNumber;

  /// Whether this is a request to the user, from the user, or a friend.
  final FriendStatus status;

  /// Creates a friend from all of its fields.
  const Friend({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.phoneNumber,
    required this.status,
  });

  /// Creates a friend from a friend_requests row that also fetched both
  /// people's profiles as requester and addressee.
  ///
  /// params:
  /// - row: the row Supabase returned
  /// - currentUserId: the signed-in user's id, to tell which side is them
  /// returns: the other person, with the request's status
  factory Friend.fromRow(Map<String, dynamic> row, String currentUserId) {
    final sentByMe = row['requester_id'] == currentUserId;
    final other =
        (sentByMe ? row['addressee'] : row['requester'])
            as Map<String, dynamic>? ??
        const {};
    final accepted = row['status'] == 'accepted';
    return Friend(
      userId: (sentByMe ? row['addressee_id'] : row['requester_id']) as String,
      displayName: other['display_name'] as String? ?? '',
      avatarUrl: other['avatar_url'] as String?,
      phoneNumber: other['phone_number'] as String?,
      status: accepted
          ? FriendStatus.friends
          : sentByMe
          ? FriendStatus.outgoing
          : FriendStatus.incoming,
    );
  }
}

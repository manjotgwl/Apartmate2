import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_type.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_status.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/models/friends/friend.dart';
import 'package:opendoor/models/friends/friend_status.dart';
import 'package:opendoor/models/profile/profile.dart';

/// Id of the signed-in user used across the tests.
const currentUserId = 'user-1';

/// Builds a test [Profile].
///
/// params:
/// - id: the profile's id, defaults to the current user
/// - name: the display name
/// - bio: the bio text
/// - interests: the profile's interests
Profile profile({
  String id = currentUserId,
  String name = 'Alex',
  String bio = 'Hello',
  List<String> interests = const ['Gaming'],
}) => Profile(
  id: id,
  displayName: name,
  bio: bio,
  phoneNumber: '+12065550100',
  interests: interests,
  avatarUrl: null,
);

/// Builds a test [Friend] named Taylor.
///
/// params:
/// - id: the other person's user id
/// - status: where the request stands, defaults to an incoming request
Friend friend({
  String id = 'user-2',
  FriendStatus status = FriendStatus.incoming,
}) => Friend(
  userId: id,
  displayName: 'Taylor',
  avatarUrl: null,
  phoneNumber: '+12065550101',
  status: status,
);

/// Builds an open request [ForumPost] written by the current user.
///
/// params:
/// - id: the post's id
ForumPost post({String id = 'post-1'}) {
  final now = DateTime(2026, 1, 1, 12);
  return ForumPost(
    id: id,
    authorId: currentUserId,
    title: 'Need a drill',
    description: 'Can I borrow one?',
    type: PostType.request,
    contact: '555-0100',
    status: PostStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

/// Builds a one-hour study [Event].
///
/// params:
/// - id: the event's id
/// - hostId: the host's user id, defaults to the current user
/// - title: the event's title
/// - goingCount: how many people are going
/// - maxPeople: the event's capacity
/// - startsAt: when it starts, defaults to January 2, 2026 at noon
Event event({
  String id = 'event-1',
  String hostId = currentUserId,
  String title = 'Study together',
  int goingCount = 1,
  int maxPeople = 6,
  DateTime? startsAt,
}) {
  final start = startsAt ?? DateTime(2026, 1, 2, 12);
  return Event(
    id: id,
    hostId: hostId,
    title: title,
    type: EventType.study,
    startsAt: start,
    endsAt: start.add(const Duration(hours: 1)),
    placeName: 'Community library',
    latitude: 47.61,
    longitude: -122.31,
    details: 'Bring notes',
    maxPeople: maxPeople,
    goingCount: goingCount,
  );
}

import 'dart:async';
import 'dart:typed_data';

import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_attendee.dart';
import 'package:opendoor/models/events/rsvp_status.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_status.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/models/friends/friend.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/repositories/events/calendar_repository.dart';
import 'package:opendoor/repositories/events/event_repository.dart';
import 'package:opendoor/repositories/forum/forum_repository.dart';
import 'package:opendoor/repositories/friends/friend_repository.dart';
import 'package:opendoor/repositories/location/location_repository.dart';
import 'package:opendoor/repositories/profile/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeEventRepository extends EventRepository {
  FakeEventRepository({
    List<Event>? events,
    Map<String, RsvpStatus>? rsvps,
    List<EventAttendee>? attendees,
  }) : events = [...?events],
       rsvps = {...?rsvps},
       attendees = [...?attendees],
       super(_unusedClient);

  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  List<Event> events;
  Map<String, RsvpStatus> rsvps;
  List<EventAttendee> attendees;
  Object? fetchError;
  Object? mutationError;
  Object? rsvpError;
  Object? attendeesError;
  int fetchCount = 0;
  final changes = StreamController<void>.broadcast();
  var nextId = 1;

  @override
  Future<List<Event>> fetchEvents({
    required DateTime from,
    required DateTime to,
  }) async {
    fetchCount++;
    if (fetchError != null) throw fetchError!;
    return events
        .where(
          (event) =>
              !event.startsAt.isBefore(from) && event.startsAt.isBefore(to),
        )
        .toList();
  }

  @override
  Future<Map<String, RsvpStatus>> fetchMyRsvps(String userId) async {
    if (fetchError != null) throw fetchError!;
    return {...rsvps};
  }

  @override
  Future<List<EventAttendee>> fetchAttendees(String eventId) async {
    if (attendeesError != null) throw attendeesError!;
    return [...attendees];
  }

  @override
  Future<Event> createEvent(Event event) async {
    if (mutationError != null) throw mutationError!;
    final created = event.copyWith();
    final saved = Event(
      id: 'event-${nextId++}',
      hostId: created.hostId,
      title: created.title,
      type: created.type,
      startsAt: created.startsAt,
      endsAt: created.endsAt,
      placeName: created.placeName,
      latitude: created.latitude,
      longitude: created.longitude,
      details: created.details,
      maxPeople: created.maxPeople,
      goingCount: created.goingCount,
    );
    events.add(saved);
    changes.add(null);
    return saved;
  }

  @override
  Future<void> updateEvent(Event event) async {
    if (mutationError != null) throw mutationError!;
    final index = events.indexWhere((item) => item.id == event.id);
    if (index >= 0) events[index] = event;
    changes.add(null);
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    if (mutationError != null) throw mutationError!;
    events.removeWhere((event) => event.id == eventId);
    changes.add(null);
  }

  @override
  Future<void> setRsvp({
    required String eventId,
    required RsvpStatus status,
  }) async {
    if (rsvpError != null) throw rsvpError!;
    rsvps[eventId] = status;
    changes.add(null);
  }

  @override
  Future<void> removeRsvp(String eventId) async {
    if (rsvpError != null) throw rsvpError!;
    rsvps.remove(eventId);
    changes.add(null);
  }

  @override
  Stream<void> watchChanges() => changes.stream;

  Future<void> dispose() => changes.close();
}

class FakeCalendarRepository extends CalendarRepository {
  Object? error;
  final added = <Event>[];

  @override
  Future<void> addEvent(Event event) async {
    if (error != null) throw error!;
    added.add(event);
  }
}

class FakeForumRepository extends ForumRepository {
  FakeForumRepository({List<ForumPost>? posts})
    : posts = [...?posts],
      super(_unusedClient);

  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  List<ForumPost> posts;
  Object? error;
  var nextId = 1;

  @override
  Future<List<ForumPost>> getActivePosts() async {
    if (error != null) throw error!;
    return posts.where((post) => post.status == PostStatus.open).toList();
  }

  @override
  Future<List<ForumPost>> getPostsByUser(String id) async {
    if (error != null) throw error!;
    return posts.where((post) => post.authorId == id).toList();
  }

  @override
  Future<ForumPost> createPost({
    required String title,
    required String description,
    required PostType type,
    required String contact,
  }) async {
    if (error != null) throw error!;
    final now = DateTime.now();
    final post = ForumPost(
      id: 'post-${nextId++}',
      authorId: 'user-1',
      title: title,
      description: description,
      type: type,
      contact: contact,
      status: PostStatus.open,
      createdAt: now,
      updatedAt: now,
    );
    posts.insert(0, post);
    return post;
  }

  @override
  Future<void> resolvePost(String id) async {
    if (error != null) throw error!;
    final index = posts.indexWhere((post) => post.id == id);
    if (index >= 0) {
      final post = posts[index];
      posts[index] = ForumPost(
        id: post.id,
        authorId: post.authorId,
        title: post.title,
        description: post.description,
        type: post.type,
        contact: post.contact,
        status: PostStatus.closed,
        createdAt: post.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }
}

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository({Iterable<Profile> profiles = const []})
    : profiles = {for (final profile in profiles) profile.id: profile},
      super(_unusedClient);

  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  final Map<String, Profile> profiles;
  Object? error;
  Object? avatarError;

  @override
  Future<Profile> getProfile(String id) async {
    if (error != null) throw error!;
    final profile = profiles[id];
    if (profile == null) throw StateError('Missing profile');
    return profile;
  }

  @override
  Future<List<Profile>> getRecommendationProfiles(String currentUserId) async {
    if (error != null) throw error!;
    return profiles.values
        .where((profile) => profile.id != currentUserId)
        .toList();
  }

  @override
  Future<void> updateProfile(Profile profile) async {
    if (error != null) throw error!;
    profiles[profile.id] = profile;
  }

  @override
  Future<String> uploadAvatar(String userId, Uint8List bytes) async {
    if (avatarError != null) throw avatarError!;
    final url = 'https://example.test/$userId.jpg';
    final current = profiles[userId];
    if (current != null) {
      profiles[userId] = Profile(
        id: current.id,
        displayName: current.displayName,
        bio: current.bio,
        phoneNumber: current.phoneNumber,
        interests: current.interests,
        avatarUrl: url,
      );
    }
    return url;
  }
}

class FakeFriendRepository extends FriendRepository {
  FakeFriendRepository({List<Friend> people = const []})
    : _people = [...people],
      super(_unusedClient);

  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');
  final List<Friend> _people;
  Object? error;
  var sendCalls = 0;
  var acceptCalls = 0;
  var denyCalls = 0;

  @override
  Future<List<Friend>> fetchAll(String currentUserId) async {
    if (error != null) throw error!;
    return [..._people];
  }

  @override
  Future<void> sendRequest(String userId) async {
    if (error != null) throw error!;
    sendCalls++;
  }

  @override
  Future<void> accept(String requesterId, String currentUserId) async {
    if (error != null) throw error!;
    acceptCalls++;
  }

  @override
  Future<void> deny(String requesterId, String currentUserId) async {
    if (error != null) throw error!;
    denyCalls++;
  }
}

class FakeLocationRepository extends LocationRepository {
  bool serviceEnabled = true;
  LocationAccess access = LocationAccess.granted;
  Coordinates position = (latitude: 47.6, longitude: -122.3);
  Coordinates? lookupResult;
  Object? positionError;
  Object? lookupError;
  final updates = StreamController<Coordinates>.broadcast();
  var appSettingsCalls = 0;
  var locationSettingsCalls = 0;

  @override
  Future<bool> isServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Future<Coordinates> currentPosition() async {
    if (positionError != null) throw positionError!;
    return position;
  }

  @override
  Stream<Coordinates> positionUpdates() => updates.stream;

  @override
  Future<Coordinates?> lookUpPlace(String placeName) async {
    if (lookupError != null) throw lookupError!;
    return lookupResult;
  }

  @override
  Future<void> openAppSettings() async => appSettingsCalls++;

  @override
  Future<void> openLocationSettings() async => locationSettingsCalls++;

  Future<void> dispose() => updates.close();
}

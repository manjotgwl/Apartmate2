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

/// In-memory stand-in for [EventRepository] so provider tests never touch
/// Supabase. Set the error fields to make a call throw.
class FakeEventRepository extends EventRepository {
  /// Creates the fake with copies of the starting data.
  ///
  /// params:
  /// - events: events the fake starts with
  /// - rsvps: the user's RSVPs, keyed by event id
  /// - attendees: attendees returned for any event
  FakeEventRepository({
    List<Event>? events,
    Map<String, RsvpStatus>? rsvps,
    List<EventAttendee>? attendees,
  }) : events = [...?events],
       rsvps = {...?rsvps},
       attendees = [...?attendees],
       super(_unusedClient);

  /// A Supabase client that is never used, only needed by the super constructor.
  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  /// Events currently stored in the fake.
  List<Event> events;

  /// The user's RSVPs, keyed by event id.
  Map<String, RsvpStatus> rsvps;

  /// Attendees returned for any event.
  List<EventAttendee> attendees;

  /// When set, fetching events or RSVPs throws this.
  Object? fetchError;

  /// When set, creating, updating or deleting an event throws this.
  Object? mutationError;

  /// When set, setting or removing an RSVP throws this.
  Object? rsvpError;

  /// When set, fetching attendees throws this.
  Object? attendeesError;

  /// How many times [fetchEvents] was called.
  int fetchCount = 0;

  /// Emits whenever the fake's data changes, like Supabase realtime.
  final changes = StreamController<void>.broadcast();

  /// Number used for the id of the next created event.
  var nextId = 1;

  /// Returns the stored events that start in the given range.
  ///
  /// params:
  /// - from: start of the range, inclusive
  /// - to: end of the range, exclusive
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

  /// Returns a copy of the stored RSVPs.
  ///
  /// params:
  /// - userId: the user whose RSVPs to fetch
  @override
  Future<Map<String, RsvpStatus>> fetchMyRsvps(String userId) async {
    if (fetchError != null) throw fetchError!;
    return {...rsvps};
  }

  /// Returns a copy of the stored attendees.
  ///
  /// params:
  /// - eventId: the event whose attendees to fetch
  @override
  Future<List<EventAttendee>> fetchAttendees(String eventId) async {
    if (attendeesError != null) throw attendeesError!;
    return [...attendees];
  }

  /// Stores the event with a generated id and announces the change.
  ///
  /// params:
  /// - event: the event to create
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

  /// Replaces the stored event with the same id and announces the change.
  ///
  /// params:
  /// - event: the updated event
  @override
  Future<void> updateEvent(Event event) async {
    if (mutationError != null) throw mutationError!;
    final index = events.indexWhere((item) => item.id == event.id);
    if (index >= 0) events[index] = event;
    changes.add(null);
  }

  /// Removes the event and announces the change.
  ///
  /// params:
  /// - eventId: the event to delete
  @override
  Future<void> deleteEvent(String eventId) async {
    if (mutationError != null) throw mutationError!;
    events.removeWhere((event) => event.id == eventId);
    changes.add(null);
  }

  /// Saves the user's RSVP and announces the change.
  ///
  /// params:
  /// - eventId: the event being answered
  /// - status: the user's answer
  @override
  Future<void> setRsvp({
    required String eventId,
    required RsvpStatus status,
  }) async {
    if (rsvpError != null) throw rsvpError!;
    rsvps[eventId] = status;
    changes.add(null);
  }

  /// Deletes the user's RSVP and announces the change.
  ///
  /// params:
  /// - eventId: the event to remove the RSVP from
  @override
  Future<void> removeRsvp(String eventId) async {
    if (rsvpError != null) throw rsvpError!;
    rsvps.remove(eventId);
    changes.add(null);
  }

  /// Stream that emits whenever the fake's data changes.
  @override
  Stream<void> watchChanges() => changes.stream;

  /// Closes the change stream.
  Future<void> dispose() => changes.close();
}

/// Fake [CalendarRepository] that records events instead of opening Google
/// Calendar.
class FakeCalendarRepository extends CalendarRepository {
  /// When set, [addEvent] throws this.
  Object? error;

  /// Events that were added to the calendar.
  final added = <Event>[];

  /// Records the event as added.
  ///
  /// params:
  /// - event: the event to add
  @override
  Future<void> addEvent(Event event) async {
    if (error != null) throw error!;
    added.add(event);
  }
}

/// In-memory stand-in for [ForumRepository]. Set [error] to make a call throw.
class FakeForumRepository extends ForumRepository {
  /// Creates the fake with a copy of the starting posts.
  ///
  /// params:
  /// - posts: posts the fake starts with
  FakeForumRepository({List<ForumPost>? posts})
    : posts = [...?posts],
      super(_unusedClient);

  /// A Supabase client that is never used, only needed by the super constructor.
  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  /// Posts currently stored in the fake.
  List<ForumPost> posts;

  /// When set, every call throws this.
  Object? error;

  /// Number used for the id of the next created post.
  var nextId = 1;

  /// Returns the stored posts that are still open.
  @override
  Future<List<ForumPost>> getActivePosts() async {
    if (error != null) throw error!;
    return posts.where((post) => post.status == PostStatus.open).toList();
  }

  /// Returns the stored posts written by the given user.
  ///
  /// params:
  /// - id: the author's id
  @override
  Future<List<ForumPost>> getPostsByUser(String id) async {
    if (error != null) throw error!;
    return posts.where((post) => post.authorId == id).toList();
  }

  /// Stores a new open post at the front of the list, written by 'user-1'.
  ///
  /// params:
  /// - title: the post's title
  /// - description: the post's description
  /// - type: whether the post is an offer or a request
  /// - contact: how to reach the author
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

  /// Marks the stored post as closed.
  ///
  /// params:
  /// - id: the post to resolve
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

/// In-memory stand-in for [ProfileRepository]. Set [error] or [avatarError]
/// to make calls throw.
class FakeProfileRepository extends ProfileRepository {
  /// Creates the fake with the starting profiles keyed by id.
  ///
  /// params:
  /// - profiles: profiles the fake starts with
  FakeProfileRepository({Iterable<Profile> profiles = const []})
    : profiles = {for (final profile in profiles) profile.id: profile},
      super(_unusedClient);

  /// A Supabase client that is never used, only needed by the super constructor.
  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  /// Profiles currently stored in the fake, keyed by id.
  final Map<String, Profile> profiles;

  /// When set, loading and saving profiles throws this.
  Object? error;

  /// When set, uploading an avatar throws this.
  Object? avatarError;

  /// Returns the stored profile, or throws if there isn't one.
  ///
  /// params:
  /// - id: the profile's id
  @override
  Future<Profile> getProfile(String id) async {
    if (error != null) throw error!;
    final profile = profiles[id];
    if (profile == null) throw StateError('Missing profile');
    return profile;
  }

  /// Returns every stored profile except the current user's.
  ///
  /// params:
  /// - currentUserId: the user to leave out
  @override
  Future<List<Profile>> getRecommendationProfiles(String currentUserId) async {
    if (error != null) throw error!;
    return profiles.values
        .where((profile) => profile.id != currentUserId)
        .toList();
  }

  /// Replaces the stored profile with the same id.
  ///
  /// params:
  /// - profile: the updated profile
  @override
  Future<void> updateProfile(Profile profile) async {
    if (error != null) throw error!;
    profiles[profile.id] = profile;
  }

  /// Saves a fake avatar url on the stored profile and returns it.
  ///
  /// params:
  /// - userId: the user whose avatar changes
  /// - bytes: the image data, ignored by the fake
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

/// In-memory stand-in for [FriendRepository] that counts calls instead of
/// changing data. Set [error] to make a call throw.
class FakeFriendRepository extends FriendRepository {
  /// Creates the fake with a copy of the starting people.
  ///
  /// params:
  /// - people: requests and friends the fake starts with
  FakeFriendRepository({List<Friend> people = const []})
    : _people = [...people],
      super(_unusedClient);

  /// A Supabase client that is never used, only needed by the super constructor.
  static SupabaseClient get _unusedClient =>
      SupabaseClient('https://example.invalid', 'test-key');

  /// Requests and friends returned by [fetchAll].
  final List<Friend> _people;

  /// When set, every call throws this.
  Object? error;

  /// How many times [sendRequest] was called.
  var sendCalls = 0;

  /// How many times [accept] was called.
  var acceptCalls = 0;

  /// How many times [deny] was called.
  var denyCalls = 0;

  /// Returns a copy of the stored people.
  ///
  /// params:
  /// - currentUserId: the signed-in user's id
  @override
  Future<List<Friend>> fetchAll(String currentUserId) async {
    if (error != null) throw error!;
    return [..._people];
  }

  /// Counts the call without sending anything.
  ///
  /// params:
  /// - userId: the person the request would go to
  @override
  Future<void> sendRequest(String userId) async {
    if (error != null) throw error!;
    sendCalls++;
  }

  /// Counts the call without accepting anything.
  ///
  /// params:
  /// - requesterId: the person who sent the request
  /// - currentUserId: the signed-in user's id
  @override
  Future<void> accept(String requesterId, String currentUserId) async {
    if (error != null) throw error!;
    acceptCalls++;
  }

  /// Counts the call without denying anything.
  ///
  /// params:
  /// - requesterId: the person who sent the request
  /// - currentUserId: the signed-in user's id
  @override
  Future<void> deny(String requesterId, String currentUserId) async {
    if (error != null) throw error!;
    denyCalls++;
  }
}

/// Fake [LocationRepository] with settable permission, position and place
/// lookup results, so no device services are needed.
class FakeLocationRepository extends LocationRepository {
  /// Whether the fake device's location service is on.
  bool serviceEnabled = true;

  /// The permission state the fake reports.
  LocationAccess access = LocationAccess.granted;

  /// The position the fake reports.
  Coordinates position = (latitude: 47.6, longitude: -122.3);

  /// What [lookUpPlace] returns, or null for no match.
  Coordinates? lookupResult;

  /// When set, [currentPosition] throws this.
  Object? positionError;

  /// When set, [lookUpPlace] throws this.
  Object? lookupError;

  /// Emits positions to listeners of [positionUpdates].
  final updates = StreamController<Coordinates>.broadcast();

  /// How many times [openAppSettings] was called.
  var appSettingsCalls = 0;

  /// How many times [openLocationSettings] was called.
  var locationSettingsCalls = 0;

  /// Whether the fake location service is on.
  @override
  Future<bool> isServiceEnabled() async => serviceEnabled;

  /// The fake permission state, without asking.
  @override
  Future<LocationAccess> checkAccess() async => access;

  /// The fake permission state, as if the user answered the prompt.
  @override
  Future<LocationAccess> requestAccess() async => access;

  /// The fake position, or throws [positionError].
  @override
  Future<Coordinates> currentPosition() async {
    if (positionError != null) throw positionError!;
    return position;
  }

  /// Stream of positions pushed through [updates].
  @override
  Stream<Coordinates> positionUpdates() => updates.stream;

  /// Returns [lookupResult], or throws [lookupError].
  ///
  /// params:
  /// - placeName: the place being looked up
  @override
  Future<Coordinates?> lookUpPlace(String placeName) async {
    if (lookupError != null) throw lookupError!;
    return lookupResult;
  }

  /// Counts the call instead of opening app settings.
  @override
  Future<void> openAppSettings() async => appSettingsCalls++;

  /// Counts the call instead of opening location settings.
  @override
  Future<void> openLocationSettings() async => locationSettingsCalls++;

  /// Closes the position stream.
  Future<void> dispose() => updates.close();
}

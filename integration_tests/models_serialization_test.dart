import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_type.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_status.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/models/profile/profile.dart';

import 'test_support/fixtures.dart';

/// Tests that models convert to and from JSON correctly.
void main() {
  /// Checks that an [Event] decoded from JSON keeps its fields, and that
  /// copyWith changes only what it's given.
  test('event round-trips persisted fields and copyWith keeps identity', () {
    final original = event();
    final decoded = Event.fromJson({
      'id': original.id,
      'host_id': original.hostId,
      'title': original.title,
      'type': 'study',
      'starts_at': original.startsAt.toUtc().toIso8601String(),
      'ends_at': original.endsAt.toUtc().toIso8601String(),
      'place_name': original.placeName,
      'latitude': original.latitude,
      'longitude': original.longitude,
      'details': original.details,
      'max_people': original.maxPeople,
      'going_count': original.goingCount,
    });

    expect(decoded.type, EventType.study);
    expect(decoded.toJson()['type'], 'study');
    expect(decoded.copyWith(title: 'Updated').id, original.id);
    expect(decoded.copyWith(title: 'Updated').title, 'Updated');
  });

  /// Checks that [Profile] and [ForumPost] survive toJson and fromJson, with
  /// enums stored as their text values.
  test('profile and forum post serialization preserve stable enum values', () {
    final profileValue = profile(name: 'Jordan');
    final profileDecoded = Profile.fromJson(profileValue.toJson());
    expect(profileDecoded.displayName, 'Jordan');
    expect(profileDecoded.interests, ['Gaming']);

    final postValue = post();
    final postDecoded = ForumPost.fromJson(postValue.toJson());
    expect(postDecoded.type, PostType.request);
    expect(postDecoded.status, PostStatus.open);
    expect(postDecoded.toJson()['type'], 'request');
  });
}

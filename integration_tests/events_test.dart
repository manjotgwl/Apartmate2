// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:opendoor/models/events/event_problem.dart';
import 'package:opendoor/models/events/rsvp_status.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/location/location_provider.dart';

import 'test_support/fakes.dart';
import 'test_support/fixtures.dart';

/// Tests for [EventProvider] using fake repositories.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Checks that the provider loads events, ignores a bad saved radius,
  /// saves a new radius, and refetches when the repository reports a change.
  test(
    'event provider loads, persists radius, and reacts to realtime changes',
    () async {
      SharedPreferences.setMockInitialValues({'event_radius_miles': -1.0});
      final preferences = await SharedPreferences.getInstance();
      final repository = FakeEventRepository(events: [event()]);
      final location = LocationProvider(FakeLocationRepository());
      await Future<void>.delayed(Duration.zero);
      final provider = EventProvider(
        repository: repository,
        calendar: FakeCalendarRepository(),
        location: location,
        preferences: preferences,
        currentUserId: currentUserId,
        now: () => DateTime(2026, 1, 1),
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.radiusMiles, isNull);
      expect(provider.upcomingEvents.single.title, 'Study together');
      final initialFetches = repository.fetchCount;
      repository.changes.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(repository.fetchCount, greaterThan(initialFetches));

      await provider.setRadius(2.0);
      expect(provider.radiusMiles, 2.0);
      expect(preferences.getDouble('event_radius_miles'), 2.0);

      provider.dispose();
      location.dispose();
      await repository.dispose();
    },
  );

  /// Checks that RSVP, leave and create return null on success and
  /// [EventProblem.saveFailed] when the repository throws.
  test('event lifecycle maps success and failure outcomes', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = FakeEventRepository(events: [event(hostId: 'user-2')]);
    final location = LocationProvider(FakeLocationRepository());
    await Future<void>.delayed(Duration.zero);
    final provider = EventProvider(
      repository: repository,
      calendar: FakeCalendarRepository(),
      location: location,
      preferences: preferences,
      currentUserId: currentUserId,
      now: () => DateTime(2026, 1, 1),
    );
    await Future<void>.delayed(Duration.zero);
    final existing = provider.eventsOn(provider.days[1]).first;

    expect(await provider.rsvp(existing, RsvpStatus.going), isNull);
    expect(provider.myRsvp(existing), RsvpStatus.going);
    expect(await provider.leave(existing), isNull);
    expect(provider.myRsvp(existing), isNull);

    repository.rsvpError = StateError('offline');
    expect(
      await provider.rsvp(existing, RsvpStatus.maybe),
      EventProblem.saveFailed,
    );

    repository.rsvpError = null;
    repository.mutationError = StateError('offline');
    expect(
      await provider.createEvent(
        title: 'New event',
        type: existing.type,
        startsAt: DateTime(2026, 1, 3, 12),
        endsAt: DateTime(2026, 1, 3, 13),
        placeName: existing.placeName,
        latitude: existing.latitude,
        longitude: existing.longitude,
      ),
      EventProblem.saveFailed,
    );

    provider.dispose();
    location.dispose();
    await repository.dispose();
  });
}

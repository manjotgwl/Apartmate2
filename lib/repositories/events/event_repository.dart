import 'dart:async';

import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_attendee.dart';
import 'package:opendoor/models/events/rsvp_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Thrown when someone says going to an event with no spots left.
class EventFullException implements Exception {}

/// Reads and writes the events and event_attendees tables in Supabase.
/// EventProvider uses it so tests can pass in a fake one.
class EventRepository {
  /// The Supabase client used for every query.
  final SupabaseClient _client;

  /// Creates the repository.
  ///
  /// params:
  /// - client: the signed-in Supabase client
  EventRepository(this._client);

  /// Loads events that start inside a time window, soonest first.
  ///
  /// params:
  /// - from: the start of the window
  /// - to: the end of the window, not included
  /// returns: the events
  Future<List<Event>> fetchEvents({
    required DateTime from,
    required DateTime to,
  }) async {
    final data = await _client
        .from('events')
        .select()
        .gte('starts_at', from.toUtc().toIso8601String())
        .lt('starts_at', to.toUtc().toIso8601String())
        .order('starts_at');
    return data.map(Event.fromJson).toList();
  }

  /// Loads the user's RSVPs.
  ///
  /// params:
  /// - userId: the signed-in user's id
  /// returns: each event id the user joined, with going or maybe
  Future<Map<String, RsvpStatus>> fetchMyRsvps(String userId) async {
    final data = await _client
        .from('event_attendees')
        .select('event_id, status')
        .eq('user_id', userId);
    final rsvps = <String, RsvpStatus>{};
    for (final row in data) {
      final status = RsvpStatus.fromName(row['status'] as String?);
      if (status != null) {
        rsvps[row['event_id'] as String] = status;
      }
    }
    return rsvps;
  }

  /// Loads everyone who said going or maybe, with their display names.
  ///
  /// params:
  /// - eventId: the event's id
  /// returns: the attendees in the order they joined
  Future<List<EventAttendee>> fetchAttendees(String eventId) async {
    final data = await _client
        .from('event_attendees')
        .select('user_id, status, profiles(display_name)')
        .eq('event_id', eventId)
        .order('created_at');
    return data.map(EventAttendee.fromJson).toList();
  }

  /// Saves a new event. Supabase adds the host as going.
  ///
  /// params:
  /// - event: the event to save, with an empty id
  /// returns: the saved event with its real id
  Future<Event> createEvent(Event event) async {
    final data = await _client
        .from('events')
        .insert(event.toJson())
        .select()
        .single();
    return Event.fromJson(data);
  }

  /// Saves the host's changes to an event.
  ///
  /// params:
  /// - event: the edited event, with its real id
  Future<void> updateEvent(Event event) async {
    await _client.from('events').update(event.toJson()).eq('id', event.id);
  }

  /// Cancels an event, which also removes its RSVPs.
  ///
  /// params:
  /// - eventId: the event's id
  Future<void> deleteEvent(String eventId) async {
    await _client.from('events').delete().eq('id', eventId);
  }

  /// Sets the user's RSVP through the join_event database function,
  /// which checks the cap inside the database.
  ///
  /// params:
  /// - eventId: the event's id
  /// - status: going or maybe
  /// throws [EventFullException] when going is chosen and the event is full
  Future<void> setRsvp({
    required String eventId,
    required RsvpStatus status,
  }) async {
    try {
      await _client.rpc(
        'join_event',
        params: {'target_event': eventId, 'rsvp': status.name},
      );
    } on PostgrestException catch (error) {
      if (error.message.contains('event_full')) {
        throw EventFullException();
      }
      rethrow;
    }
  }

  /// Removes the user's RSVP.
  ///
  /// params:
  /// - eventId: the event's id
  Future<void> removeRsvp(String eventId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Not signed in');
    }
    await _client
        .from('event_attendees')
        .delete()
        .eq('event_id', eventId)
        .eq('user_id', userId);
  }

  /// Fires whenever anyone changes an event or an RSVP, using Supabase
  /// realtime, so every screen updates without a refresh.
  Stream<void> watchChanges() {
    late final RealtimeChannel channel;
    final controller = StreamController<void>.broadcast(
      onCancel: () => _client.removeChannel(channel),
    );
    channel = _client
        .channel('event-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'events',
          callback: (_) => controller.add(null),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'event_attendees',
          callback: (_) => controller.add(null),
        )
        .subscribe();
    return controller.stream;
  }
}

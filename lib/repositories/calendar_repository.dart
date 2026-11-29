import 'package:opendoor/models/event.dart';

/// Adds events to the user's Google Calendar. Until Google sign-in is
/// set up, adding always fails, which EventProvider reports as a
/// calendar problem without affecting the event itself.
class CalendarRepository {
  /// Adds an event to the user's primary Google Calendar.
  ///
  /// params:
  /// - event: the event to add
  Future<void> addEvent(Event event) async {
    throw UnimplementedError('Google Calendar is not set up yet');
  }
}
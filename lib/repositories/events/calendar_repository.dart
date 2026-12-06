import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:opendoor/models/events/event.dart';

/// Adds events to the user's Google Calendar through the Google Calendar
/// API. The first time, Google asks the user to pick an account and
/// allow Open Door to add calendar events.
class CalendarRepository {
  /// The Google permissions the app asks for: adding calendar events.
  static const List<String> _scopes = [
    calendar.CalendarApi.calendarEventsScope,
  ];

  /// Google sign-in's one-time setup, shared by every instance.
  static Future<void>? _setUp;

  /// Adds an event to the user's main Google Calendar.
  ///
  /// params:
  /// - event: the event to add
  /// throws if the user says no or Google can't be reached
  Future<void> addEvent(Event event) async {
    final account = await _signIn();
    final authorization =
        await account.authorizationClient.authorizationForScopes(_scopes) ??
        await account.authorizationClient.authorizeScopes(_scopes);
    final client = authorization.authClient(scopes: _scopes);
    try {
      await calendar.CalendarApi(client).events.insert(
        calendar.Event(
          summary: event.title,
          location: event.placeName,
          description: event.details,
          start: calendar.EventDateTime(dateTime: event.startsAt.toUtc()),
          end: calendar.EventDateTime(dateTime: event.endsAt.toUtc()),
        ),
        'primary',
      );
    } finally {
      client.close();
    }
  }

  /// Signs into Google, reusing the last account when it can. Google's
  /// sign-in is set up only once while the app is open, as it requires.
  Future<GoogleSignInAccount> _signIn() async {
    final signIn = GoogleSignIn.instance;
    _setUp ??= signIn.initialize(
      serverClientId: dotenv.get('GOOGLE_WEB_CLIENT_ID'),
    );
    await _setUp;
    return await signIn.attemptLightweightAuthentication() ??
        await signIn.authenticate(scopeHint: _scopes);
  }
}

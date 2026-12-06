# OpenDoor (formerly Apartmate)

OpenDoor is a Flutter app that lets neighbors that otherwise would have never met, meet. Users can discover other people with similar interests, become friends with other people by sending requests, create events and RSVP for them, post offers/requests in the community forum. The app supports English and Spanish.

## Requirements

- Must have Flutter and Dart installed, with a Dart SDK above version 3.14.0
- run `flutter pub get` to install all Dart Packages declared in `pubspec.yaml`
- run `flutter doctor` to check that your device(s) are configured and set up correctly. If there are any issues indicated by the output of the command, fix them.
- Must have an internet connection
- Must have the `.env` file setup correctly, see the Supabase configuration section below

### Supabase configuration

Get the project URL and client key for the teams Supabase project, then create a file named `.env` in the project root (at the same level as `pubspec.yaml`) 

```dotenv
SUPABASE_URL=<SUPABASE PROJECT URL>
SUPABASE_KEY=<SUPABASE PUBLISHABLE OR ANON KEY>
```

Git ignores `.env` because we do not want to push secret keys

A fresh Supabase project also needs email/password Auth, profile creation on signup, the `profiles`, `friend_requests`, `forum_posts`, `events`, and `event_attendees` tables, the `join_event` function for RSVPs, and the `avatars` storage bucket. Backend needs db and storage access policies for the operations performed in `lib/repositories`. The schema and policies are managed outside of this repository.

### Optional device features

- Google Calendar export: to set up "Add to Google Calendar" on the event details screen, enable the Google Calendar API in your Google Cloud project and add `GOOGLE_WEB_CLIENT_ID=<WEB OAUTH CLIENT ID>` to `.env`.
  - Android: create an Android OAuth client for `com.example.opendoor` using the SHA-1 fingerprint of the certificate that signs the build
  - iOS: Create an iOS OAuth client for the apps bundle ID. In `ios/Runner/Info.plist`, set `GIDClientID` to that client ID and register the reversed client ID as a URL scheme under `CFBundleURLTypes`

  If the OAuth app is in testing mode, add each Google account you plan to use as a test user. When prompted during export, sign in to Google and grant Calendar access. Core app features use Supabase and can run without Google credentials.

- Event distances: enable location services on your device and grant OpenDoor location permission to see how far away events are

## Build and run

After creating `.env`, run the following commands from the projects root:

```sh
flutter pub get
flutter run
```

flutter run may or may not ask for the device you want to run the app on, if you are, just choose the device you want to run it on.

To build an Android APK, run `flutter build apk`. On macOS, run `flutter build ios --simulator` to build for the iOS simulator.

## Project layout

| Path | What to look at |
| --- | --- |
| `lib/main.dart`, `lib/app_theme.dart` | App initialization, Supabase configuration, localization, and theme. |
| `lib/views/connectivity`, `lib/views/auth`, `lib/views/shared/tabs_view.dart` | `ConnectivityGate` handles offline access, `AuthGate` handles sessions and connects providers, and `TabsView` provides navigation after sign-in. |
| `lib/views/home`, `lib/views/friends`, `lib/views/profile` | Neighbor recommendations, friend requests, and profile editing. `RecommendationProvider` ranks neighbors by shared interests. |
| `lib/views/events`, `lib/providers/events` | Event browsing, creation, editing, and RSVPs. `EventRepository` handles Supabase event data and `CalendarRepository` exports events to Google Calendar. |
| `lib/views/forum`, `lib/providers/forum` | Community offers and requests, including post creation, details, and resolution. |
| `lib/providers`, `lib/repositories`, `lib/models` | Feature state and UI actions, access to Supabase and device services, and data types with serialization. |
| `lib/l10n` | English and Spanish message files, generated localization code, and formatting helpers. |
| `test`, `integration_tests` | Widget tests and feature tests. Flutter treats `integration_tests` as an integration-test folder, so the suites cannot run in one command. Run `flutter test test` for the widget tests, and `flutter test integration_tests -d <deviceId>` for the feature tests (for example `-d macos`; list devices with `flutter devices`). |

The root `.env` file is the app asset declared in `pubspec.yaml`.

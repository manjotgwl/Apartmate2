# OpenDoor (formerly Apartmate)

OpenDoor is a Flutter app that lets neighbors meet through shared interests, lend/borrow items, and also plan/join events. Users can discover other people with similar interests, become friends with other people by sending requests, create events and RSVP for them, post offers/requests in the community forum. The app supports English and Spanshish. 

## Requirements

- Install Flutter with a Dart SDK above version 3.14.0
- run `flutter pub get` to install all Dart Packages declared in `pubspec.yaml`
- run `flutter doctor` to check your device(s) are configured and set up correctly. If there are any issues indicated by the output of the command, fix them.
- Must use a device with an internet connection
- Must have Supabase setup correctly
- Sign up with an email address, password and phone number, or sign in with an existing account

### Supabase configuration

Get the project URL and client key for the team's Supabase project, then create a file named `.env` in the project root (at the same level as `pubspec.yaml`) 

```dotenv
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_KEY=your-publishable-or-anon-key
```

Git ignores `.env`.

A fresh Supabase project also needs email/password Auth, profile creation on signup, the `profiles`, `friend_requests`, `forum_posts`, `events`, and `event_attendees` tables, the `join_event` function for RSVPs, and the `avatars` storage bucket. Backend needs db and storage access policies for the operations performed in `lib/repositories`. The schema and polices are managed outside of this repository.

### Optional device features

- Google Calendar export, enable the Google Calendar API in the OAuth project and add `GOOGLE_WEB_CLIENT_ID=your-web-oauth-client-id` to `.env`. On Android, register the app ID `com.example.opendoor` and the SHA-1 of the signing certificate used for the build. On iOS, configure the matching iOS OAuth client ID an dreversed URL scheme in `ios/Runner/Info.plist`. If the OAuth app is in testing mode, and the Google Account is a test user. The user authorizes Calendar access when exporting an event. Core app features use Supabase without Google credentials.
- Event Distances, enable device location services and grant the app location permission to see distances to events.

## Build and run

From the repository root, after creating `.env`, run the following commands:

```sh
flutter pub get
flutter run
```

When prompted to choose a device, choose the device you want to run the app on.

To build an Android APK, run `flutter build apk`. On macOS, run `flutter build ios --simulator` to build for the iOS simulator.

## Project layout

| Path | What to look at |
| --- | --- |
| [lib/main.dart](lib/main.dart), [lib/app_theme.dart](lib/app_theme.dart) | App initialization, Supabase configuration, localization, and theme. |
| [lib/views/connectivity](lib/views/connectivity/), [lib/views/auth](lib/views/auth/), [lib/views/shared/tabs_view.dart](lib/views/shared/tabs_view.dart) | `ConnectivityGate` handles offline access, `AuthGate` handles sessions and connects providers, and `TabsView` provides navigation after sign-in. |
| [lib/views/home](lib/views/home/), [lib/views/friends](lib/views/friends/), [lib/views/profile](lib/views/profile/) | Neighbor recommendations, friend requests, and profile editing. [RecommendationProvider](lib/providers/recommendation/recommendation_provider.dart) ranks neighbors by shared interests. |
| [lib/views/events](lib/views/events/), [lib/providers/events](lib/providers/events/) | Event browsing, creation, editing, and RSVPs. [EventRepository](lib/repositories/events/event_repository.dart) handles Supabase event data and [CalendarRepository](lib/repositories/events/calendar_repository.dart) exports events to Google Calendar. |
| [lib/views/forum](lib/views/forum/), [lib/providers/forum](lib/providers/forum/) | Community offers and requests, including post creation, details, and resolution. |
| [lib/providers](lib/providers/), [lib/repositories](lib/repositories/), [lib/models](lib/models/) | Feature state and UI actions, access to Supabase and device services, and data types with serialization. |
| [lib/l10n](lib/l10n/) | English and Spanish message files, generated localization code, and formatting helpers. |
| [test](test/), [integration_tests](integration_tests/) | Widget tests and feature tests. Run both suites with `flutter test test integration_tests`. |

The root `.env` file is the app asset declared in `pubspec.yaml`.

# OpenDoor Data Design and Data Flow

## Data Design

OpenDoor defines Dart classes under `lib/models/` and uses repositories to translate database rows from Supabase into the following Dart objects:
- Profiles: Stores basic user info (id, name, bio, phone number, interests, profile image, etc). 
- Events: Contains event information like host, title, type, start and end times, place name and coordinates, optional details, maximum attendance, and the going count. Event attendance is a separate relationship between a user and an event, with an RSVP status of going/maybe. 
- Forum Posts: Contains post information like author, title, description, type (offer/request), contact information, status (open/reserved/closed), and creation/update times. The forum displays posts by most recently created.
- Friend requests: Stored as a relationship between the requester and requested user. The app turns each row into a `Friend` model from the current user's point of view, with a status of incoming/outgoing/friends. Accepting a friend request updates the status and rejecting it deletes the request.
- Location and preferences: The location provider holds the phone's live GPS coordinates locally and is kept separate from the user profile. Event distance filters and the selected language are also saved locally to the device.
- Typed enums: represent values such as RSVP status, event type, and failures. This keeps feature logic explicit and lets the views display localized messages instead of relying on raw database strings.

The main relationships are: 
- A profile can host many events and author many forum posts
- Users and events are connected through attendance records
- Users are connected to other users through friend request records. 

## Data Flow

OpenDoor is split into three layers: the view (UI), providers (state manager), and repositories (data access). Views render values exposed by providers and forward user actions to them. Providers own the in-memory state and feature rules. Repositories handle Supabase queries, phone location access, image storage, or Google Calendar operations. This keeps database and device APIs out of the widgets.

Upon starting the app, `main.dart` makes `SharedPreferences` and `LocaleProvider` available first. Once a user is signed in, `AuthGate` creates providers for that specific user's profile, recommendations, friends, events, forum posts, and location. Signing out then switching to a different account creates fresh providers, so user data does not leak between accounts.

Each provider extends Flutter's `ChangeNotifier`. Views use `context.watch<T>()` listens for updates and `context.read<T>()` to trigger an action. For example, the home view watches the recommendation and event state for recommended users to friend. Tapping the skip button calls the recommendation provider, which updates its skipped IDs and notifies listeners. The UI then rebuilds from the updated list.

Most provider actions follow a 4 step loop:
1. Set `isLoading = true` and call `notifyListeners()` so the view can show progress or disable controls (like a spinner or disabling a button).
2. Call a repository to load or save data and convert Supabase rows to model objects.
3. Update the provider's local model/list state, or record an error upon failure.
4. Set `isLoading = false` and call `notifyListeners()` so the UI redraws with the new data.

The event and location provider also have real time reactivity by listening to Supabase Realtime. When an event is created or the RSVP to an event changes, the list updates automatically for all users. A user's location and distance away from events also changes when the phone's coordinates change. The phone location remains in device state, only event place coordinates are stored with events. This makes the interface reactive since views read the latest provider state rather than querying Supabase directly, and provider notifications trigger rebuilds when data or operation status changes.

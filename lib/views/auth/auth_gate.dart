import 'package:flutter/material.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/forum/forum_provider.dart';
import 'package:opendoor/providers/friends/friend_provider.dart';
import 'package:opendoor/providers/location/location_provider.dart';
import 'package:opendoor/providers/profile/profile_provider.dart';
import 'package:opendoor/providers/recommendation/recommendation_provider.dart';
import 'package:opendoor/repositories/auth/auth_repository.dart';
import 'package:opendoor/repositories/events/calendar_repository.dart';
import 'package:opendoor/repositories/events/event_repository.dart';
import 'package:opendoor/repositories/forum/forum_repository.dart';
import 'package:opendoor/repositories/friends/friend_repository.dart';
import 'package:opendoor/repositories/location/location_repository.dart';
import 'package:opendoor/repositories/profile/profile_repository.dart';
import 'package:opendoor/views/shared/tabs_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:opendoor/views/auth/login_view.dart';

import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  final AuthRepository authRepository;

  const AuthGate({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: authRepository.authStateChanges,
      builder: (context, snapshot) {
        final user = authRepository.currentUser;

        if (user == null) {
          return LoginView(authRepository: authRepository);
        }

        // key makes sure different users get different providers
        return MultiProvider(
          key: ValueKey(user.id),
          providers: [
            ChangeNotifierProvider(
              create: (_) =>
                  ForumProvider(ForumRepository(Supabase.instance.client))
                    ..loadPosts(),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  ProfileProvider(ProfileRepository(Supabase.instance.client))
                    ..loadProfile(user.id),
            ),
            ChangeNotifierProvider(
              create: (_) => RecommendationProvider(
                repository: ProfileRepository(Supabase.instance.client),
                currentUserId: user.id,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => FriendProvider(
                repository: FriendRepository(Supabase.instance.client),
                currentUserId: user.id,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => LocationProvider(LocationRepository()),
            ),
            ChangeNotifierProvider(
              create: (context) => EventProvider(
                repository: EventRepository(Supabase.instance.client),
                calendar: CalendarRepository(),
                location: context.read<LocationProvider>(),
                preferences: context.read<SharedPreferences>(),
                currentUserId: user.id,
              ),
            ),
          ],
          child: TabsView(
            authRepository: authRepository,
            currentUserId: user.id,
          ),
        );
      },
    );
  }
}

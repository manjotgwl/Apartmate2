import 'package:flutter/material.dart';
import 'package:opendoor/providers/event_provider.dart';
import 'package:opendoor/providers/forum_provider.dart';
import 'package:opendoor/providers/friend_provider.dart';
import 'package:opendoor/providers/location_provider.dart';
import 'package:opendoor/providers/profile_provider.dart';
import 'package:opendoor/providers/recommendation_provider.dart';
import 'package:opendoor/repositories/auth_repository.dart';
import 'package:opendoor/repositories/calendar_repository.dart';
import 'package:opendoor/repositories/event_repository.dart';
import 'package:opendoor/repositories/forum_repository.dart';
import 'package:opendoor/repositories/friend_repository.dart';
import 'package:opendoor/repositories/location_repository.dart';
import 'package:opendoor/repositories/profile_repository.dart';
import 'package:opendoor/views/tabs_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_view.dart';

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
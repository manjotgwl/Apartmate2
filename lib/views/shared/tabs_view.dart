import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/repositories/auth/auth_repository.dart';
import 'package:opendoor/views/events/events_view.dart';
import 'package:opendoor/views/forum/forum_view.dart';
import 'package:opendoor/views/home/home_view.dart';
import 'package:opendoor/views/profile/profile_view.dart';

/// The main screen after logging in, with a bottom bar for switching
/// between Home, Forum, Events, and Profile. Each tab keeps its place
/// when the user switches away and back.
class TabsView extends StatefulWidget {
  /// Lets the Profile tab sign the user out.
  final AuthRepository authRepository;

  /// The signed-in user's id.
  final String currentUserId;

  /// Creates the tabs screen for the signed-in user.
  ///
  /// params:
  /// - authRepository: passed to the Profile tab for signing out
  /// - currentUserId: the signed-in user's id, passed to the Forum tab
  const TabsView({
    super.key,
    required this.authRepository,
    required this.currentUserId,
  });

  @override
  State<TabsView> createState() => _TabsViewState();
}

/// The state for the tabs screen.
class _TabsViewState extends State<TabsView> {
  /// Position of the selected tab, starting at Home.
  int _index = 0;

  /// Builds the selected tab above the bottom navigation bar.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomeView(),
          ForumView(currentUserId: widget.currentUserId),
          const EventsView(),
          ProfileView(authRepository: widget.authRepository),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            key: Key('homeTab'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: l10n.home,
          ),
          NavigationDestination(
            key: Key('forumTab'),
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: l10n.forum,
          ),
          NavigationDestination(
            key: Key('eventsTab'),
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: l10n.events,
          ),
          NavigationDestination(
            key: Key('profileTab'),
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

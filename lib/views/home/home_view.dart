import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/friends/friend_status.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/friends/friend_provider.dart';
import 'package:opendoor/providers/recommendation/recommendation_provider.dart';
import 'package:opendoor/views/shared/app_logo.dart';
import 'package:opendoor/views/events/event_details_view.dart';
import 'package:opendoor/views/events/event_helpers.dart';
import 'package:provider/provider.dart';

/// Home feed with upcoming events and a swipeable deck of neighbors.
class HomeView extends StatefulWidget {
  /// Creates the Home page.
  const HomeView({super.key});

  /// Creates the state for the Home page.
  @override
  State<HomeView> createState() => _HomeViewState();
}

/// The state for the Home page.
class _HomeViewState extends State<HomeView> {
  /// Controls the swipeable deck of neighbor cards.
  final _deckController = PageController(viewportFraction: 0.88);

  /// Frees the deck controller.
  @override
  void dispose() {
    _deckController.dispose();
    super.dispose();
  }

  /// Builds the upcoming events row and the neighbor deck, with a refresh
  /// button in the app bar.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recommendations = context.watch<RecommendationProvider>();
    final events = context.watch<EventProvider>();
    final friends = context.watch<FriendProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: Icon(
              Icons.refresh,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              recommendations.load();
              events.load();
              friends.load();
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(l10n.upcomingEvents),
            SizedBox(height: 84, child: _eventsRow(events.upcomingEvents)),
            const SizedBox(height: 12),
            _heading(
              l10n.meetNeighbors,
              trailing: recommendations.recommendations.isEmpty
                  ? null
                  : l10n.peopleCount(recommendations.recommendations.length),
            ),
            Expanded(child: _peopleDeck(recommendations, friends)),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  /// A section heading, with optional gray text on the right.
  ///
  /// params:
  /// - text: the heading text
  /// - trailing: optional gray text at the end of the row
  Widget _heading(String text, {String? trailing}) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
        ],
      ),
    );
  }

  /// The upcoming events as a row of date tiles, or a note when there are
  /// none.
  ///
  /// params:
  /// - upcoming: the events to show
  Widget _eventsRow(List<Event> upcoming) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    if (upcoming.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          l10n.noUpcomingEvents,
          style: TextStyle(color: scheme.onPrimaryContainer),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: upcoming.length,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) => _dateTile(upcoming[index]),
    );
  }

  /// One upcoming event: a date block, then the title, time, and place.
  /// Tapping it opens the event's details.
  ///
  /// params:
  /// - event: the event to show
  Widget _dateTile(Event event) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: scheme.outlineVariant),
    );
    final month = MaterialLocalizations.of(context)
        .formatShortMonthDay(event.startsAt)
        .replaceAll(RegExp(r'[0-9]'), '')
        .trim()
        .toUpperCase();
    void open() => openEventPage(context, EventDetailsView(event: event));
    return SizedBox(
      width: 210,
      // One button that reads the whole event, not the loose month, day, title,
      // time, and place.
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label:
            '${event.title}, ${eventWhen(context, event)}, ${event.placeName}',
        onTap: open,
        child: Material(
          color: scheme.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          month,
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${event.startsAt.day}',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          eventTime(context, event.startsAt),
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          event.placeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The deck of neighbor cards, or a message when there's no one to show.
  ///
  /// params:
  /// - provider: the recommended neighbors
  /// - friends: used for the add friend buttons
  Widget _peopleDeck(RecommendationProvider provider, FriendProvider friends) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    if (provider.isLoading && provider.recommendations.isEmpty) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (provider.recommendations.isEmpty) {
      return Center(
        child: Text(
          provider.error == null
              ? l10n.noRecommendations
              : recommendationProblemText(l10n, provider.error!),
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return PageView.builder(
      controller: _deckController,
      itemCount: provider.recommendations.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: _profileCard(provider, friends, provider.recommendations[index]),
      ),
    );
  }

  /// One neighbor: photo, name, shared interests, bio, and the add friend
  /// and skip buttons.
  ///
  /// params:
  /// - provider: used to find shared interests and skip the neighbor
  /// - friends: used for the add friend button
  /// - profile: the neighbor to show
  Widget _profileCard(
    RecommendationProvider provider,
    FriendProvider friends,
    Profile profile,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final shared = provider.sharedInterests(profile);
    final avatarUrl = profile.avatarUrl;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decorative: the person's name is read right below.
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: scheme.primaryContainer,
                  backgroundImage: avatarUrl == null
                      ? null
                      : NetworkImage(avatarUrl),
                  child: avatarUrl == null
                      ? Icon(Icons.person, size: 44, color: scheme.primary)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                profile.displayName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (shared.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final interest in shared) _chip(interest)],
                ),
              ],
              if (profile.bio.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  profile.bio,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _friendButton(friends, profile),
                  OutlinedButton(
                    key: Key('skip_${profile.id}'),
                    onPressed: () {
                      provider.dismiss(profile.id);
                      if (provider.recommendations.isNotEmpty &&
                          _deckController.hasClients) {
                        _deckController.jumpToPage(0);
                      }
                    },
                    child: Text(l10n.skip),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A small rounded label for a shared interest.
  ///
  /// params:
  /// - text: the interest
  Widget _chip(String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Add friend, or accept their request, or a label once a request is
  /// sent or they're already friends.
  ///
  /// params:
  /// - friends: the provider that sends or accepts the request
  /// - profile: the neighbor the button is for
  Widget _friendButton(FriendProvider friends, Profile profile) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final status = friends.statusWith(profile.id);
    if (status == FriendStatus.outgoing || status == FriendStatus.friends) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, size: 18, color: scheme.onPrimaryContainer),
            const SizedBox(width: 6),
            Text(
              status == FriendStatus.friends ? l10n.friends : l10n.requestSent,
              style: TextStyle(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return FilledButton.icon(
      key: Key('addFriend_${profile.id}'),
      onPressed: friends.isLoading ? null : () => friends.add(profile.id),
      icon: const Icon(Icons.favorite_border),
      label: Text(
        status == FriendStatus.incoming ? l10n.acceptRequest : l10n.addFriend,
      ),
    );
  }
}

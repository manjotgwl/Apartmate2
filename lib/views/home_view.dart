import 'package:flutter/material.dart';
import 'package:opendoor/models/event.dart';
import 'package:opendoor/models/friend_status.dart';
import 'package:opendoor/providers/event_provider.dart';
import 'package:opendoor/providers/friend_provider.dart';
import 'package:opendoor/providers/recommendation_provider.dart';
import 'package:opendoor/views/events/event_details_view.dart';
import 'package:opendoor/views/events/event_helpers.dart';
import 'package:provider/provider.dart';

/// Home feed with upcoming events and a horizontally swipeable people deck.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const _purple = Color(0xFF370078);
  static const _tan = Color(0xFFC0AD7E);
  final _deckController = PageController(viewportFraction: 0.91);

  @override
  void dispose() {
    _deckController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recommendations = context.watch<RecommendationProvider>();
    final events = context.watch<EventProvider>();
    final friends = context.watch<FriendProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F7),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'OpenDoor',
          style: TextStyle(
            color: _purple,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh, color: _purple),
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
        child: _homeContent(recommendations, events.upcomingEvents, friends),
      ),
    );
  }

  Widget _homeContent(
    RecommendationProvider provider,
    List<Event> upcoming,
    FriendProvider friends,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 20, 22, 12),
          child: Text(
            'Upcoming Events',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(height: 116, child: _eventsRow(upcoming)),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              const Text(
                'Meet your neighbors',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (provider.recommendations.isNotEmpty)
                Text(
                  '${provider.recommendations.length} people',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(child: _peopleDeck(provider, friends)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _eventsRow(List<Event> upcoming) {
    if (upcoming.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        scrollDirection: Axis.horizontal,
        children: [
          Container(
            width: 260,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _tan.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No upcoming events yet',
              style: TextStyle(color: Colors.brown.shade700),
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      scrollDirection: Axis.horizontal,
      itemCount: upcoming.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final event = upcoming[index];
        return GestureDetector(
          onTap: () => openEventPage(context, EventDetailsView(event: event)),
          child: Container(
            width: 220,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _tan,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${eventDayLabel(context, event.startsAt)}, '
                  '${eventTime(context, event.startsAt)} · ${event.placeName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _peopleDeck(RecommendationProvider provider, FriendProvider friends) {
    if (provider.isLoading && provider.recommendations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.recommendations.isEmpty) {
      return Center(
        child: Text(
          provider.errorMessage ?? 'No recommendations yet. Check back soon!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      );
    }
    return PageView.builder(
      controller: _deckController,
      itemCount: provider.recommendations.length,
      itemBuilder: (context, index) {
        final profile = provider.recommendations[index];
        final shared = provider.sharedInterests(profile);
        final avatarUrl = profile.avatarUrl;
        final friendStatus = friends.statusWith(profile.id);
        final added =
            friendStatus == FriendStatus.outgoing ||
            friendStatus == FriendStatus.friends;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Container(
            decoration: BoxDecoration(
              color: _purple,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: _tan,
                        backgroundImage: avatarUrl == null
                            ? null
                            : NetworkImage(avatarUrl),
                        child: avatarUrl == null
                            ? const Icon(Icons.person, size: 48, color: _purple)
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        profile.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (shared.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            'You both like ${shared.join(', ')}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
                      if (profile.bio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            profile.bio,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FloatingActionButton.small(
                        key: Key('addFriend_${profile.id}'),
                        heroTag: 'like-${profile.id}',
                        backgroundColor: _tan,
                        foregroundColor: _purple,
                        tooltip: switch (friendStatus) {
                          FriendStatus.friends => 'Friends',
                          FriendStatus.outgoing => 'Request sent',
                          FriendStatus.incoming => 'Accept friend request',
                          null => 'Add ${profile.displayName} as a friend',
                        },
                        onPressed: added || friends.isLoading
                            ? null
                            : () => friends.add(profile.id),
                        child: Icon(
                          added ? Icons.favorite : Icons.favorite_border,
                        ),
                      ),
                      const SizedBox(width: 12),
                      FloatingActionButton.small(
                        heroTag: 'dismiss-${profile.id}',
                        backgroundColor: _tan,
                        foregroundColor: _purple,
                        tooltip: 'Skip ${profile.displayName}',
                        onPressed: () {
                          provider.dismiss(profile.id);
                          if (provider.recommendations.isNotEmpty &&
                              _deckController.hasClients) {
                            _deckController.jumpToPage(0);
                          }
                        },
                        child: const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
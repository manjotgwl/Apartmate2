import 'package:flutter/material.dart';
import 'package:opendoor/models/event.dart';
import 'package:opendoor/providers/recommendation_provider.dart';
import 'package:opendoor/repositories/auth_repository.dart';
import 'package:provider/provider.dart';

/// Home feed with upcoming events and a horizontally swipeable people deck.
class HomeView extends StatefulWidget {
  final AuthRepository authRepository;

  /// Events can be supplied by the event feed when that page is connected.
  final List<Event> upcomingEvents;

  const HomeView({
    super.key,
    required this.authRepository,
    this.upcomingEvents = const [],
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const _purple = Color(0xFF370078);
  static const _tan = Color(0xFFC0AD7E);
  final _deckController = PageController(viewportFraction: 0.91);
  int _tabIndex = 0;

  @override
  void dispose() {
    _deckController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recommendations = context.watch<RecommendationProvider>();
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
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout, color: _purple),
            onPressed: () => widget.authRepository.signOut(),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _tabIndex == 0
            ? _homeContent(recommendations)
            : _placeholderTab(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: _tan.withOpacity(0.28),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.event_outlined), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Forum'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _homeContent(RecommendationProvider provider) {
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
        SizedBox(height: 116, child: _eventsRow()),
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
                  '${provider.recommendations.length} nearby',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(child: _peopleDeck(provider)),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _eventsRow() {
    if (widget.upcomingEvents.isEmpty) {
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
      itemCount: widget.upcomingEvents.length,
      separatorBuilder: (context, index) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final event = widget.upcomingEvents[index];
        return Container(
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
              Text(event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${event.startsAt.hour.toString().padLeft(2, '0')}:${event.startsAt.minute.toString().padLeft(2, '0')} · ${event.placeName}',
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      },
    );
  }

  Widget _peopleDeck(RecommendationProvider provider) {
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
        final distance = provider.distanceMilesTo(profile);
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
                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: _tan,
                        child: Icon(Icons.person, size: 48, color: _purple),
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
                      if (distance != null) ...[
                        const SizedBox(height: 4),
                        Text('${distance.toStringAsFixed(1)} mi away',
                            style: const TextStyle(color: Colors.white70)),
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
                        heroTag: 'like-${profile.id}',
                        backgroundColor: _tan,
                        foregroundColor: _purple,
                        tooltip: 'Like ${profile.displayName}',
                        onPressed: () {},
                        child: const Icon(Icons.favorite_border),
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

  Widget _placeholderTab() {
    const labels = ['Home', 'Events', 'Forum', 'Profile'];
    return Center(
      child: Text(
        '${labels[_tabIndex]} page coming soon',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      ),
    );
  }
}

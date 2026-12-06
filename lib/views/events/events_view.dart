import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/location/location_status.dart';
import 'package:opendoor/models/events/rsvp_status.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/location/location_provider.dart';
import 'package:opendoor/views/events/event_details_view.dart';
import 'package:opendoor/views/events/event_form_view.dart';
import 'package:opendoor/views/events/event_helpers.dart';
import 'package:provider/provider.dart';

/// The Events page: pick a day and a distance, see that day's events,
/// join one, or create a new one.
class EventsView extends StatefulWidget {
  /// Creates the Events page.
  const EventsView({super.key});

  /// Creates the state for the Events page.
  @override
  State<EventsView> createState() => _EventsViewState();
}

/// The state for the Events page.
class _EventsViewState extends State<EventsView> {
  /// Which day in the day chips is selected.
  int _dayIndex = 0;

  /// Builds the day chips, the distance filter, the location banner, and
  /// the selected day's events.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final events = context.watch<EventProvider>();
    final location = context.watch<LocationProvider>();
    final dayEvents = events.eventsOn(events.days[_dayIndex]);
    final banner = locationBannerText(context, location.status);
    final blocked =
        location.status == LocationStatus.serviceOff ||
        location.status == LocationStatus.deniedForever;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.events)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('createEventButton'),
        heroTag: 'createEventButton',
        elevation: 0,
        highlightElevation: 0,
        onPressed: () => openEventPage(context, const EventFormView()),
        icon: const Icon(Icons.add),
        label: Text(l10n.create),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              spacing: 8,
              children: [
                for (var i = 0; i < events.days.length; i++)
                  ChoiceChip(
                    key: Key('day_$i'),
                    label: Text(eventDayLabel(context, events.days[i])),
                    selected: i == _dayIndex,
                    onSelected: (_) => setState(() => _dayIndex = i),
                  ),
              ],
            ),
          ),
          if (events.hasLocation)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  const Icon(Icons.near_me, size: 18),
                  Text(l10n.distance),
                  DropdownButton<int>(
                    key: const Key('radiusDropdown'),
                    value: EventProvider.radiusOptions.indexOf(
                      events.radiusMiles,
                    ),
                    items: [
                      for (
                        var i = 0;
                        i < EventProvider.radiusOptions.length;
                        i++
                      )
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            eventRadiusLabel(
                              context,
                              EventProvider.radiusOptions[i],
                            ),
                          ),
                        ),
                    ],
                    onChanged: (i) =>
                        events.setRadius(EventProvider.radiusOptions[i!]),
                  ),
                ],
              ),
            ),
          if (banner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: ListTile(
                shape: eventShape(context),
                tileColor: Theme.of(context).colorScheme.tertiaryContainer,
                leading: const Icon(Icons.location_off),
                title: Text(banner),
                trailing: TextButton(
                  onPressed: blocked ? location.openSettings : location.refresh,
                  child: Text(blocked ? l10n.settings : l10n.tryAgain),
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                if (!location.hasLocation) {
                  location.refresh();
                }
                await events.load();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  // A heading lets TalkBack users jump past the day chips.
                  Semantics(
                    header: true,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        eventDayLabel(context, events.days[_dayIndex]),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  if (events.loadProblem != null)
                    Text(eventProblemText(l10n, events.loadProblem!)),
                  if (events.isLoading && dayEvents.isEmpty)
                    Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: l10n.loading,
                      ),
                    ),
                  if (!events.isLoading && dayEvents.isEmpty)
                    Center(child: Text(l10n.noEventsThisDay)),
                  for (final event in dayEvents) _eventTile(events, event),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// One event as a rounded tile. Tapping it opens the details page.
  ///
  /// params:
  /// - events: the provider the tile reads from
  /// - event: the event to show
  Widget _eventTile(EventProvider events, Event event) {
    final l10n = AppLocalizations.of(context)!;
    final now = events.isHappeningNow(event) ? '${l10n.happeningNow}\n' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: ValueKey(event.id),
        shape: eventShape(context),
        tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
        isThreeLine: true,
        leading: Icon(
          eventTypeIcon(event.type),
          semanticLabel: eventTypeLabel(l10n, event.type),
        ),
        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$now${eventWhen(context, event)}\n${event.placeName}\n'
          '${eventDistance(context, events.distanceMilesTo(event))} · '
          '${eventGoingText(context, event)}',
        ),
        trailing: _joinButton(events, event),
        onTap: () => openEventPage(context, EventDetailsView(event: event)),
      ),
    );
  }

  /// A Join button, or text saying Hosting, Going, or Full.
  ///
  /// params:
  /// - events: the provider the RSVP goes through
  /// - event: the event to join
  Widget _joinButton(EventProvider events, Event event) {
    final l10n = AppLocalizations.of(context)!;
    if (events.isHost(event)) {
      return Text(l10n.hosting);
    }
    if (events.myRsvp(event) == RsvpStatus.going) {
      return Text(l10n.going);
    }
    if (events.isFull(event)) {
      return Text(l10n.full);
    }
    Future<void> join() async {
      final messenger = ScaffoldMessenger.of(context);
      final problem = await events.rsvp(event, RsvpStatus.going);
      if (problem != null) {
        messenger.showSnackBar(
          SnackBar(content: Text(eventProblemText(l10n, problem))),
        );
      }
    }

    // Every row says "Join", so name the event for screen readers.
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.joinEventLabel(event.title),
      onTap: join,
      child: FilledButton.tonal(
        key: Key('join_${event.id}'),
        onPressed: join,
        child: Text(l10n.join),
      ),
    );
  }
}

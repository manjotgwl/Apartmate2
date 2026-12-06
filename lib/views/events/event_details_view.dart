import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_problem.dart';
import 'package:opendoor/models/events/rsvp_status.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/views/events/event_form_view.dart';
import 'package:opendoor/views/events/event_helpers.dart';
import 'package:provider/provider.dart';

/// Shows one event and who's going. Guests can say going or maybe, and
/// the host can edit or cancel it.
class EventDetailsView extends StatefulWidget {
  /// The event as it was when the page opened.
  final Event event;

  /// Creates the details page for [event].
  const EventDetailsView({super.key, required this.event});

  /// Creates the state for the details page.
  @override
  State<EventDetailsView> createState() => _EventDetailsViewState();
}

/// The state for the details page.
class _EventDetailsViewState extends State<EventDetailsView> {
  /// Whether an action is running, which disables the buttons.
  bool _busy = false;

  /// Loads the list of people going when the page opens.
  @override
  void initState() {
    super.initState();
    context.read<EventProvider>().loadAttendees(widget.event.id);
  }

  /// Builds the event info, the going and maybe buttons, the calendar
  /// button, and the lists of attendees.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final events = context.watch<EventProvider>();
    final event = _latest(events);
    final isHost = events.isHost(event);
    final ended = events.hasEnded(event);
    final mine = events.myRsvp(event);
    final full = events.isFull(event) && mine != RsvpStatus.going;

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [
          if (isHost && !ended)
            IconButton(
              key: const Key('editEventButton'),
              tooltip: l10n.editTooltip,
              onPressed: () =>
                  openEventPage(context, EventFormView(existing: event)),
              icon: const Icon(Icons.edit),
            ),
          if (isHost)
            IconButton(
              key: const Key('cancelEventButton'),
              tooltip: l10n.cancelTooltip,
              onPressed: _busy ? null : () => _cancel(events, event),
              icon: const Icon(Icons.delete),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          eventBox(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Icon(eventTypeIcon(event.type)),
                    Text(
                      events.isHappeningNow(event)
                          ? '${eventTypeLabel(l10n, event.type)} · ${l10n.happeningNow}'
                          : eventTypeLabel(l10n, event.type),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(eventWhen(context, event)),
                Text(event.placeName),
                Text(eventDistance(context, events.distanceMilesTo(event))),
                Text(eventGoingText(context, event)),
              ],
            ),
          ),
          if (event.details.isNotEmpty) ...[
            const SizedBox(height: 12),
            eventBox(context, Text(event.details)),
          ],
          const SizedBox(height: 16),
          if (ended) Text(l10n.eventEnded),
          if (isHost && !ended) Text(l10n.hostingGoing),
          if (!isHost && !ended)
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _rsvpButton(events, event, RsvpStatus.going, !full),
                ),
                Expanded(
                  child: _rsvpButton(events, event, RsvpStatus.maybe, true),
                ),
              ],
            ),
          if (mine != null && !ended)
            TextButton(
              key: const Key('leaveEventButton'),
              onPressed: _busy ? null : () => _run(events.leave(event)),
              child: Text(l10n.leaveEvent),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('addToCalendarButton'),
            onPressed: _busy || ended
                ? null
                : () => _run(
                    events.addToGoogleCalendar(event),
                    success: l10n.addedToCalendar,
                  ),
            icon: const Icon(Icons.event),
            label: Text(l10n.addToCalendar),
          ),
          const SizedBox(height: 16),
          eventBox(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  l10n.eventGoingLabel,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_names(events, event, RsvpStatus.going)),
                const SizedBox(height: 6),
                Text(
                  l10n.eventMaybeLabel,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_names(events, event, RsvpStatus.maybe)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The newest copy of the event, or the one the page opened with.
  ///
  /// params:
  /// - events: the provider that holds the loaded events
  Event _latest(EventProvider events) {
    for (final day in events.days) {
      for (final event in events.eventsOn(day)) {
        if (event.id == widget.event.id) {
          return event;
        }
      }
    }
    return widget.event;
  }

  /// A pill button for going or maybe. It's filled in when it's the
  /// user's answer, and tapping it again takes the answer back.
  ///
  /// params:
  /// - events: the provider the RSVP goes through
  /// - event: the event being answered
  /// - status: the answer this button gives
  /// - enabled: false when the button should be disabled (the event is full)
  Widget _rsvpButton(
    EventProvider events,
    Event event,
    RsvpStatus status,
    bool enabled,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final selected = events.myRsvp(event) == status;
    final onPressed = _busy || !enabled
        ? null
        : () =>
              _run(selected ? events.leave(event) : events.rsvp(event, status));
    final label = Text(enabled ? rsvpLabel(l10n, status) : l10n.full);
    final key = Key('${status.name}Button');
    return selected
        ? FilledButton(key: key, onPressed: onPressed, child: label)
        : OutlinedButton(key: key, onPressed: onPressed, child: label);
  }

  /// The names of everyone with [status], separated by commas.
  ///
  /// params:
  /// - events: the provider that holds the attendees
  /// - event: the event to list people for
  /// - status: going or maybe
  String _names(EventProvider events, Event event, RsvpStatus status) {
    final names = [
      for (final person in events.attendeesFor(event.id))
        if (person.status == status) person.displayName,
    ];
    return names.isEmpty
        ? AppLocalizations.of(context)!.noOneYet
        : names.join(', ');
  }

  /// Runs an event action, then shows what went wrong, or [success] if
  /// it worked.
  ///
  /// params:
  /// - action: the provider call to wait for
  /// - success: the message to show when there is no problem
  Future<EventProblem?> _run(
    Future<EventProblem?> action, {
    String? success,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final problem = await action;
    if (mounted) {
      setState(() => _busy = false);
    }
    final text = problem == null ? success : eventProblemText(l10n, problem);
    if (text != null) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
    return problem;
  }

  /// Asks the host to confirm, then cancels the event and goes back.
  ///
  /// params:
  /// - events: the provider that cancels the event
  /// - event: the event to cancel
  Future<void> _cancel(EventProvider events, Event event) async {
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelEventForEveryone),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.keepIt),
          ),
          TextButton(
            key: const Key('confirmCancelButton'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.cancelEvent),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final problem = await _run(
      events.cancelEvent(event),
      success: l10n.eventCanceled,
    );
    if (problem == null) {
      navigator.pop();
    }
  }
}

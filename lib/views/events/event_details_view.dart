import 'package:flutter/material.dart';
import 'package:opendoor/models/event.dart';
import 'package:opendoor/models/event_problem.dart';
import 'package:opendoor/models/rsvp_status.dart';
import 'package:opendoor/providers/event_provider.dart';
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

  @override
  State<EventDetailsView> createState() => _EventDetailsViewState();
}

class _EventDetailsViewState extends State<EventDetailsView> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    context.read<EventProvider>().loadAttendees(widget.event.id);
  }

  @override
  Widget build(BuildContext context) {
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
              tooltip: 'Edit event',
              onPressed: () =>
                  openEventPage(context, EventFormView(existing: event)),
              icon: const Icon(Icons.edit),
            ),
          if (isHost)
            IconButton(
              key: const Key('cancelEventButton'),
              tooltip: 'Cancel event',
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
                          ? '${event.type.name} · Happening now'
                          : event.type.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(eventWhen(context, event)),
                Text(event.placeName),
                Text(eventDistance(events.distanceMilesTo(event))),
                Text(eventGoingText(event)),
              ],
            ),
          ),
          if (event.details.isNotEmpty) ...[
            const SizedBox(height: 12),
            eventBox(context, Text(event.details)),
          ],
          const SizedBox(height: 16),
          if (ended) const Text('This event has ended.'),
          if (isHost && !ended) const Text("You're hosting, so you're going."),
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
              child: const Text('Leave event'),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('addToCalendarButton'),
            onPressed: _busy || ended
                ? null
                : () => _run(
                    events.addToGoogleCalendar(event),
                    success: 'Added to Google Calendar.',
                  ),
            icon: const Icon(Icons.event),
            label: const Text('Add to Google Calendar'),
          ),
          const SizedBox(height: 16),
          eventBox(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                const Text(
                  'Going',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_names(events, event, RsvpStatus.going)),
                const SizedBox(height: 6),
                const Text(
                  'Maybe',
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
  Widget _rsvpButton(
    EventProvider events,
    Event event,
    RsvpStatus status,
    bool enabled,
  ) {
    final selected = events.myRsvp(event) == status;
    final onPressed = _busy || !enabled
        ? null
        : () =>
              _run(selected ? events.leave(event) : events.rsvp(event, status));
    final label = Text(enabled ? status.name : 'full');
    final key = Key('${status.name}Button');
    return selected
        ? FilledButton(key: key, onPressed: onPressed, child: label)
        : OutlinedButton(key: key, onPressed: onPressed, child: label);
  }

  /// The names of everyone with [status], separated by commas.
  String _names(EventProvider events, Event event, RsvpStatus status) {
    final names = [
      for (final person in events.attendeesFor(event.id))
        if (person.status == status) person.displayName,
    ];
    return names.isEmpty ? 'no one yet' : names.join(', ');
  }

  /// Runs an event action, then shows what went wrong, or [success] if
  /// it worked.
  Future<EventProblem?> _run(
    Future<EventProblem?> action, {
    String? success,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final problem = await action;
    if (mounted) {
      setState(() => _busy = false);
    }
    final text = problem == null ? success : eventProblemText(problem);
    if (text != null) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
    return problem;
  }

  /// Asks the host to confirm, then cancels the event and goes back.
  Future<void> _cancel(EventProvider events, Event event) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this event for everyone?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            key: const Key('confirmCancelButton'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel event'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final problem = await _run(
      events.cancelEvent(event),
      success: 'Event canceled.',
    );
    if (problem == null) {
      navigator.pop();
    }
  }
}
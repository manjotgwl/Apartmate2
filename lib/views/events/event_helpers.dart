import 'package:flutter/material.dart';
import 'package:opendoor/models/event.dart';
import 'package:opendoor/models/event_form_issue.dart';
import 'package:opendoor/models/event_problem.dart';
import 'package:opendoor/models/event_type.dart';
import 'package:opendoor/models/location_status.dart';
import 'package:opendoor/providers/event_provider.dart';
import 'package:opendoor/providers/location_provider.dart';
import 'package:provider/provider.dart';

/// Opens an Events page and passes along the providers it needs.
void openEventPage(BuildContext context, Widget page) {
  final events = context.read<EventProvider>();
  final location = context.read<LocationProvider>();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: events),
          ChangeNotifierProvider.value(value: location),
        ],
        child: page,
      ),
    ),
  );
}

/// The rounded outline shared by the boxes and tiles on the Events pages.
RoundedRectangleBorder eventShape(BuildContext context) {
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
  );
}

/// A rounded, lightly shaded box that groups related things together.
Widget eventBox(BuildContext context, Widget child) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: ShapeDecoration(
      shape: eventShape(context),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
    ),
    child: child,
  );
}

/// The icon for an event type.
IconData eventTypeIcon(EventType type) {
  return switch (type) {
    EventType.coffee => Icons.local_cafe,
    EventType.study => Icons.menu_book,
    EventType.food => Icons.restaurant,
    EventType.errand => Icons.shopping_bag,
    EventType.other => Icons.star,
  };
}

/// The message shown when an event action doesn't work.
String eventProblemText(EventProblem problem) {
  return switch (problem) {
    EventProblem.loadFailed => "Couldn't load events.",
    EventProblem.full => 'This event is full.',
    EventProblem.ended => 'This event has ended.',
    EventProblem.hostCannotLeave => "Hosts can't leave their own event.",
    EventProblem.notHost => 'Only the host can change this event.',
    EventProblem.invalidForm => 'Fix the form first.',
    EventProblem.calendarFailed => "Couldn't add it to Google Calendar.",
    EventProblem.saveFailed => "Couldn't save. Check your connection.",
  };
}

/// The message shown for a problem with the create or edit form.
String eventFormIssueText(EventFormIssue issue) {
  return switch (issue) {
    EventFormIssue.titleMissing => 'Add a title.',
    EventFormIssue.titleTooLong => 'The title is too long.',
    EventFormIssue.placeMissing => 'Add where it is.',
    EventFormIssue.detailsTooLong => 'The details are too long.',
    EventFormIssue.startInPast => 'Pick a start time in the future.',
    EventFormIssue.startTooFar => 'Pick a day in the next 14 days.',
    EventFormIssue.endNotAfterStart => 'End time must be after the start.',
    EventFormIssue.maxPeopleOutOfRange => 'Pick 2 to 20 people.',
    EventFormIssue.maxPeopleBelowGoing => 'More people are already going.',
  };
}

/// The message shown when no coordinates could be found for a place.
const String eventPlaceNotFoundText =
    "Couldn't find that place. Try a fuller address or turn on location.";

/// A day's name: Today, Tomorrow, or the date.
String eventDayLabel(BuildContext context, DateTime day) {
  final today = DateUtils.dateOnly(DateTime.now());
  if (DateUtils.isSameDay(day, today)) {
    return 'Today';
  }
  if (DateUtils.isSameDay(day, DateUtils.addDaysToDate(today, 1))) {
    return 'Tomorrow';
  }
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

/// A time of day in the phone's format, such as 3:00 PM.
String eventTime(BuildContext context, DateTime time) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// When an event happens, such as "Today, 3:00 PM - 4:00 PM".
String eventWhen(BuildContext context, Event event) {
  final day = eventDayLabel(context, event.startsAt);
  return '$day, ${eventTime(context, event.startsAt)} - '
      '${eventTime(context, event.endsAt)}';
}

/// How far away an event is, or a hint when location is off.
String eventDistance(double? miles) {
  return miles == null ? 'Distance unknown' : '$miles mi away';
}

/// How full an event is, such as "3 of 6 going".
String eventGoingText(Event event) {
  return '${event.goingCount} of ${event.maxPeople} going';
}

/// A distance filter choice, such as "1.0 mi" or "Anywhere".
String eventRadiusLabel(double? miles) {
  return miles == null ? 'Anywhere' : '$miles mi';
}

/// Why distances are hidden, or null when location is working.
String? locationBannerText(LocationStatus status) {
  return switch (status) {
    LocationStatus.checking || LocationStatus.available => null,
    LocationStatus.serviceOff => 'Location is off, so distances are hidden.',
    LocationStatus.denied => 'Allow location to see distances.',
    LocationStatus.deniedForever => 'Location is blocked in Settings.',
    LocationStatus.failed => "Couldn't find your location.",
  };
}
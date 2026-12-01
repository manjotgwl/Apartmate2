import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_form_issue.dart';
import 'package:opendoor/models/events/event_problem.dart';
import 'package:opendoor/models/events/event_type.dart';
import 'package:opendoor/models/location/location_status.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/location/location_provider.dart';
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

RoundedRectangleBorder eventShape(BuildContext context) {
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
  );
}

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

IconData eventTypeIcon(EventType type) => switch (type) {
  EventType.coffee => Icons.local_cafe,
  EventType.study => Icons.menu_book,
  EventType.food => Icons.restaurant,
  EventType.errand => Icons.shopping_bag,
  EventType.other => Icons.star,
};

String eventProblemText(AppLocalizations l10n, EventProblem problem) =>
    switch (problem) {
      EventProblem.loadFailed => l10n.couldNotLoadEvents,
      EventProblem.full => l10n.eventFull,
      EventProblem.ended => l10n.eventEnded,
      EventProblem.hostCannotLeave => l10n.eventHostCannotLeave,
      EventProblem.notHost => l10n.eventNotHost,
      EventProblem.invalidForm => l10n.eventInvalidForm,
      EventProblem.calendarFailed => l10n.eventCalendarFailed,
      EventProblem.saveFailed => l10n.eventSaveFailed,
    };

String eventFormIssueText(AppLocalizations l10n, EventFormIssue issue) =>
    switch (issue) {
      EventFormIssue.titleMissing => l10n.addTitle,
      EventFormIssue.titleTooLong => l10n.titleTooLong,
      EventFormIssue.placeMissing => l10n.addWhere,
      EventFormIssue.detailsTooLong => l10n.detailsTooLong,
      EventFormIssue.startInPast => l10n.startInFuture,
      EventFormIssue.startTooFar => l10n.startWithinDays,
      EventFormIssue.endNotAfterStart => l10n.endAfterStart,
      EventFormIssue.maxPeopleOutOfRange => l10n.peopleRange,
      EventFormIssue.maxPeopleBelowGoing => l10n.peopleAlreadyGoing,
    };

String eventDayLabel(BuildContext context, DateTime day) {
  final l10n = AppLocalizations.of(context)!;
  final today = DateUtils.dateOnly(DateTime.now());
  if (DateUtils.isSameDay(day, today)) return l10n.today;
  if (DateUtils.isSameDay(day, DateUtils.addDaysToDate(today, 1))) {
    return l10n.tomorrow;
  }
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

String eventTime(BuildContext context, DateTime time) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

String eventWhen(BuildContext context, Event event) {
  final l10n = AppLocalizations.of(context)!;
  return l10n.eventWhen(
    eventDayLabel(context, event.startsAt),
    eventTime(context, event.endsAt),
    eventTime(context, event.startsAt),
  );
}

String eventDistance(BuildContext context, double? miles) {
  final l10n = AppLocalizations.of(context)!;
  return miles == null ? l10n.distanceUnknown : l10n.distanceAway(miles);
}

String eventGoingText(BuildContext context, Event event) {
  return AppLocalizations.of(context)!
      .eventGoing(event.goingCount, event.maxPeople);
}

String eventRadiusLabel(BuildContext context, double? miles) {
  final l10n = AppLocalizations.of(context)!;
  return miles == null ? l10n.anywhere : l10n.radiusMiles(miles);
}

String? locationBannerText(BuildContext context, LocationStatus status) {
  final l10n = AppLocalizations.of(context)!;
  return switch (status) {
    LocationStatus.checking || LocationStatus.available => null,
    LocationStatus.serviceOff => l10n.locationOff,
    LocationStatus.denied => l10n.allowLocation,
    LocationStatus.deniedForever => l10n.locationBlocked,
    LocationStatus.failed => l10n.locationFailed,
  };
}

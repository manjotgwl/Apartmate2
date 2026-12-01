import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/models/events/event.dart';
import 'package:opendoor/models/events/event_form_issue.dart';
import 'package:opendoor/models/events/event_type.dart';
import 'package:opendoor/providers/events/event_provider.dart';
import 'package:opendoor/providers/location/location_provider.dart';
import 'package:opendoor/views/events/event_helpers.dart';
import 'package:provider/provider.dart';

/// The form for creating an event, or editing one the user hosts. The
/// Title and Details fields have undo and redo buttons.
class EventFormView extends StatefulWidget {
  /// The event being edited, or null when creating a new one.
  final Event? existing;

  /// Creates the form, filled in from [existing] when editing.
  const EventFormView({super.key, this.existing});

  @override
  State<EventFormView> createState() => _EventFormViewState();
}

class _EventFormViewState extends State<EventFormView> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _details = TextEditingController();
  final _titleUndo = UndoHistoryController();
  final _detailsUndo = UndoHistoryController();
  late EventType _type;
  late DateTime _startsAt;
  late DateTime _endsAt;
  late int _maxPeople;
  Set<EventFormIssue> _issues = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final now = DateTime.now();
    _startsAt =
        existing?.startsAt ??
        DateTime(now.year, now.month, now.day, now.hour + 1);
    _endsAt = existing?.endsAt ?? _startsAt.add(EventProvider.defaultLength);
    _type = existing?.type ?? EventType.other;
    _maxPeople = existing?.maxPeople ?? EventProvider.defaultMaxPeople;
    _title.text = existing?.title ?? '';
    _place.text = existing?.placeName ?? '';
    _details.text = existing?.details ?? '';
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _details.dispose();
    _titleUndo.dispose();
    _detailsUndo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final going = widget.existing?.goingCount ?? 0;
    final fewest = going > EventProvider.minPeople
        ? going
        : EventProvider.minPeople;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? l10n.createEvent : l10n.editEvent,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            _textField('title', l10n.title, _title, _titleUndo, 60),
            DropdownButtonFormField<EventType>(
              key: const Key('eventTypeDropdown'),
              initialValue: _type,
              decoration: InputDecoration(
                labelText: l10n.type,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final type in EventType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Row(
                      spacing: 8,
                      children: [
                        Icon(eventTypeIcon(type), size: 20),
                        Text(switch (type) {
                          EventType.coffee => l10n.eventTypeCoffee,
                          EventType.study => l10n.eventTypeStudy,
                          EventType.food => l10n.eventTypeFood,
                          EventType.errand => l10n.eventTypeErrand,
                          EventType.other => l10n.eventTypeOther,
                        }),
                      ],
                    ),
                  ),
              ],
              onChanged: (type) => setState(() => _type = type!),
            ),
            _pickerTile(
              Icons.calendar_today,
              l10n.date,
              eventDayLabel(context, _startsAt),
              _pickDate,
            ),
            _pickerTile(
              Icons.schedule,
              l10n.starts,
              eventTime(context, _startsAt),
              () => _pickTime(start: true),
            ),
            _pickerTile(
              Icons.schedule,
              l10n.ends,
              eventTime(context, _endsAt),
              () => _pickTime(start: false),
            ),
            TextField(
              key: const Key('event_place_field'),
              controller: _place,
              decoration: InputDecoration(
                labelText: l10n.where,
                helperText: l10n.placeHelper,
                border: const OutlineInputBorder(),
              ),
            ),
            _textField(
              'details',
              l10n.detailsOptional,
              _details,
              _detailsUndo,
              300,
            ),
            DropdownButtonFormField<int>(
              key: const Key('maxPeopleDropdown'),
              initialValue: _maxPeople,
              decoration: InputDecoration(
                labelText: l10n.maxPeople,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (var n = fewest; n <= EventProvider.maxPeopleLimit; n++)
                  DropdownMenuItem(value: n, child: Text('$n')),
              ],
              onChanged: (n) => setState(() => _maxPeople = n!),
            ),
            for (final issue in _issues)
              Text(
                eventFormIssueText(l10n, issue),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            FilledButton(
              key: const Key('saveEventButton'),
              onPressed: _saving ? null : _save,
              child: Text(widget.existing == null ? l10n.create : l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  /// A text field with undo and redo buttons next to it.
  Widget _textField(
    String name,
    String label,
    TextEditingController controller,
    UndoHistoryController undo,
    int maxLength,
  ) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: Key('event_${name}_field'),
            controller: controller,
            undoController: undo,
            maxLength: maxLength,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        IconButton(
          key: Key('undo_$name'),
          tooltip: AppLocalizations.of(context)!.undoField(
            name == 'title'
                ? AppLocalizations.of(context)!.fieldTitle
                : AppLocalizations.of(context)!.fieldDetails,
          ),
          onPressed: undo.undo,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          key: Key('redo_$name'),
          tooltip: AppLocalizations.of(context)!.redoField(
            name == 'title'
                ? AppLocalizations.of(context)!.fieldTitle
                : AppLocalizations.of(context)!.fieldDetails,
          ),
          onPressed: undo.redo,
          icon: const Icon(Icons.redo),
        ),
      ],
    );
  }

  /// A rounded row that opens a date or time picker when tapped.
  Widget _pickerTile(
    IconData icon,
    String label,
    String value,
    VoidCallback onTap,
  ) {
    return ListTile(
      shape: eventShape(context),
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      onTap: onTap,
    );
  }

  /// Picks the day, limited to the next 14 days.
  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = DateUtils.dateOnly(_startsAt);
    final picked = await showDatePicker(
      context: context,
      initialDate: start.isBefore(today) ? today : start,
      firstDate: today,
      lastDate: DateUtils.addDaysToDate(today, EventProvider.daysShown - 1),
    );
    if (picked != null) {
      _setStart(
        DateTime(
          picked.year,
          picked.month,
          picked.day,
          _startsAt.hour,
          _startsAt.minute,
        ),
      );
    }
  }

  /// Picks the start or end time. Ends are on the same day as the start.
  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start ? _startsAt : _endsAt),
    );
    if (picked == null) {
      return;
    }
    final time = DateTime(
      _startsAt.year,
      _startsAt.month,
      _startsAt.day,
      picked.hour,
      picked.minute,
    );
    if (start) {
      _setStart(time);
    } else {
      setState(() => _endsAt = time);
    }
  }

  /// Moves the start time, keeping the event the same length.
  void _setStart(DateTime start) {
    setState(() {
      _endsAt = start.add(_endsAt.difference(_startsAt));
      _startsAt = start;
    });
  }

  /// Checks the form, finds the place, then creates or saves the event.
  Future<void> _save() async {
    final events = context.read<EventProvider>();
    final location = context.read<LocationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    final place = _place.text.trim();
    setState(() {
      _issues = events.validate(
        title: _title.text,
        startsAt: _startsAt,
        endsAt: _endsAt,
        placeName: place,
        details: _details.text,
        maxPeople: _maxPeople,
        existing: existing,
      );
    });
    if (_issues.isNotEmpty) {
      return;
    }
    setState(() => _saving = true);
    final spot = existing != null && existing.placeName == place
        ? (latitude: existing.latitude, longitude: existing.longitude)
        : await location.coordinatesFor(place);
    if (!mounted) {
      return;
    }
    if (spot == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.couldNotFindPlace),
        ),
      );
      setState(() => _saving = false);
      return;
    }
    final problem = existing == null
        ? await events.createEvent(
            title: _title.text,
            type: _type,
            startsAt: _startsAt,
            endsAt: _endsAt,
            placeName: place,
            latitude: spot.latitude,
            longitude: spot.longitude,
            details: _details.text,
            maxPeople: _maxPeople,
          )
        : await events.updateEvent(
            original: existing,
            updated: existing.copyWith(
              title: _title.text.trim(),
              type: _type,
              startsAt: _startsAt,
              endsAt: _endsAt,
              placeName: place,
              latitude: spot.latitude,
              longitude: spot.longitude,
              details: _details.text.trim(),
              maxPeople: _maxPeople,
            ),
          );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          problem == null
              ? AppLocalizations.of(context)!.saved
              : eventProblemText(AppLocalizations.of(context)!, problem),
        ),
      ),
    );
    if (problem == null) {
      navigator.maybePop();
    }
  }
}

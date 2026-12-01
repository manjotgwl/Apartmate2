import 'package:opendoor/l10n/generated/app_localizations.dart';

String formatPostAge(AppLocalizations l10n, DateTime timestamp) {
  final age = DateTime.now().difference(timestamp);
  if (age.inDays > 0) return l10n.daysAgo(age.inDays);
  if (age.inHours > 0) return l10n.hoursAgo(age.inHours);
  if (age.inMinutes > 0) return l10n.minutesAgo(age.inMinutes);
  return l10n.justNow;
}

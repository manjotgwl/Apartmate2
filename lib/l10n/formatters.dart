import 'package:opendoor/l10n/generated/app_localizations.dart';

/// Describes how long ago something happened, such as "3 hours ago", in the
/// app's current language.
///
/// params:
/// - l10n: the translations to use
/// - timestamp: when it happened
String formatPostAge(AppLocalizations l10n, DateTime timestamp) {
  final age = DateTime.now().difference(timestamp);
  if (age.inDays > 0) return l10n.daysAgo(age.inDays);
  if (age.inHours > 0) return l10n.hoursAgo(age.inHours);
  if (age.inMinutes > 0) return l10n.minutesAgo(age.inMinutes);
  return l10n.justNow;
}

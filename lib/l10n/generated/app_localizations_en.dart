// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'OpenDoor';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Español';

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshFriends => 'Refresh friends';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get enterPhoneNumber => 'Enter your phone number';

  @override
  String get phoneCountryCode => 'Enter a phone number with country code';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get unknownErrorTryAgain => 'Unknown error, try again';

  @override
  String get dontHaveAccount => 'Don\'t have an account yet? Sign up';

  @override
  String get checkEmailConfirmation =>
      'Check your email to confirm your account.';

  @override
  String get noInternetConnection => 'No Internet Connection';

  @override
  String get connectToInternet => 'Please connect to the internet.';

  @override
  String get home => 'Home';

  @override
  String get forum => 'Forum';

  @override
  String get events => 'Events';

  @override
  String get profile => 'Profile';

  @override
  String get upcomingEvents => 'Upcoming events';

  @override
  String get noUpcomingEvents => 'No upcoming events yet';

  @override
  String get meetNeighbors => 'Meet your neighbors';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No people',
    );
    return '$_temp0';
  }

  @override
  String get noRecommendations => 'No recommendations yet. Check back soon!';

  @override
  String get skip => 'Skip';

  @override
  String get friends => 'Friends';

  @override
  String get requestSent => 'Request sent';

  @override
  String get acceptRequest => 'Accept request';

  @override
  String get addFriend => 'Add friend';

  @override
  String get neighbor => 'Neighbor';

  @override
  String get requests => 'Requests';

  @override
  String get noRequests => 'No requests.';

  @override
  String get accept => 'Accept';

  @override
  String get deny => 'Deny';

  @override
  String get pending => 'Pending';

  @override
  String get noPendingRequests => 'No pending requests.';

  @override
  String get myFriends => 'My friends';

  @override
  String get noFriends =>
      'No friends yet. Tap the heart on Home to add people.';

  @override
  String get noPhoneNumber => 'No phone number';

  @override
  String get myProfile => 'My Profile';

  @override
  String get profileNotAvailable => 'Profile not available';

  @override
  String get retry => 'Retry';

  @override
  String get signOut => 'Sign out';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get displayName => 'Display Name';

  @override
  String get bio => 'Bio';

  @override
  String get enterDisplayName => 'Enter your display name';

  @override
  String get interests => 'Interests';

  @override
  String get selectInterests =>
      'Select interests to connect with similar people';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get contact => 'Contact';

  @override
  String get newPost => 'New Post';

  @override
  String get createPost => 'Create Post';

  @override
  String get postType => 'Post Type';

  @override
  String get offer => 'Offer';

  @override
  String get request => 'Request';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get contactMe => 'Contact me';

  @override
  String get enterTitle => 'Enter a title';

  @override
  String get enterDescription => 'Enter a description';

  @override
  String get enterContact => 'Enter how people can contact you';

  @override
  String get publishPost => 'Publish Post';

  @override
  String get unableToCreatePost => 'Unable to create post.';

  @override
  String get emptyForum => 'No posts yet. Start the conversation!';

  @override
  String get markPostResolved => 'Mark this post resolved?';

  @override
  String get postRemovedFromForum => 'It will be removed from the forum.';

  @override
  String get cancel => 'Cancel';

  @override
  String get resolve => 'Resolve';

  @override
  String get postDetails => 'Post details';

  @override
  String get createdThisPost => 'You created this post';

  @override
  String get markResolved => 'Mark resolved';

  @override
  String get failedToResolvePost => 'Unable to resolve post.';

  @override
  String get justNow => 'Just now';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get createEvent => 'Create event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get create => 'Create';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved.';

  @override
  String get type => 'Type';

  @override
  String get date => 'Date';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get where => 'Where';

  @override
  String get placeHelper => 'Pick a public spot, like a cafe or library.';

  @override
  String get detailsOptional => 'Details (optional)';

  @override
  String get maxPeople => 'Max people';

  @override
  String undoField(String field) {
    return 'Undo $field';
  }

  @override
  String redoField(String field) {
    return 'Redo $field';
  }

  @override
  String get distance => 'Distance:';

  @override
  String get settings => 'Settings';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noEventsThisDay => 'No events on this day yet.';

  @override
  String get happeningNow => 'Happening now';

  @override
  String get hosting => 'Hosting';

  @override
  String get going => 'Going';

  @override
  String get maybe => 'Maybe';

  @override
  String get full => 'Full';

  @override
  String get join => 'Join';

  @override
  String get eventEnded => 'This event has ended.';

  @override
  String get hostingGoing => 'You\'re hosting, so you\'re going.';

  @override
  String get leaveEvent => 'Leave event';

  @override
  String get addToCalendar => 'Add to Google Calendar';

  @override
  String get addedToCalendar => 'Added to Google Calendar.';

  @override
  String get cancelEvent => 'Cancel event';

  @override
  String get eventCanceled => 'Event canceled.';

  @override
  String get cancelEventForEveryone => 'Cancel this event for everyone?';

  @override
  String get keepIt => 'Keep it';

  @override
  String get noOneYet => 'No one yet';

  @override
  String get eventTypeCoffee => 'Coffee';

  @override
  String get eventTypeStudy => 'Study';

  @override
  String get eventTypeFood => 'Food';

  @override
  String get eventTypeErrand => 'Errand';

  @override
  String get eventTypeOther => 'Other';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String eventWhen(Object day, Object end, Object start) {
    return '$day, $start - $end';
  }

  @override
  String get distanceUnknown => 'Distance unknown';

  @override
  String distanceAway(double miles) {
    return '$miles mi away';
  }

  @override
  String eventGoing(int going, int max) {
    return '$going of $max going';
  }

  @override
  String get anywhere => 'Anywhere';

  @override
  String radiusMiles(double miles) {
    return '$miles mi';
  }

  @override
  String get locationOff => 'Location is off, so distances are hidden.';

  @override
  String get allowLocation => 'Allow location to see distances.';

  @override
  String get locationBlocked => 'Location is blocked in Settings.';

  @override
  String get locationFailed => 'Couldn\'t find your location.';

  @override
  String get couldNotFindPlace =>
      'Couldn\'t find that place. Try a fuller address or turn on location.';

  @override
  String get couldNotLoadEvents => 'Couldn\'t load events.';

  @override
  String get eventFull => 'This event is full.';

  @override
  String get eventHostCannotLeave => 'Hosts can\'t leave their own event.';

  @override
  String get eventNotHost => 'Only the host can change this event.';

  @override
  String get eventInvalidForm => 'Fix the form first.';

  @override
  String get eventCalendarFailed => 'Couldn\'t add it to Google Calendar.';

  @override
  String get eventSaveFailed => 'Couldn\'t save. Check your connection.';

  @override
  String get addTitle => 'Add a title.';

  @override
  String get titleTooLong => 'The title is too long.';

  @override
  String get addWhere => 'Add where it is.';

  @override
  String get detailsTooLong => 'The details are too long.';

  @override
  String get startInFuture => 'Pick a start time in the future.';

  @override
  String get startWithinDays => 'Pick a day in the next 14 days.';

  @override
  String get endAfterStart => 'End time must be after the start.';

  @override
  String get peopleRange => 'Pick 2 to 20 people.';

  @override
  String get peopleAlreadyGoing => 'More people are already going.';

  @override
  String get editTooltip => 'Edit event';

  @override
  String get cancelTooltip => 'Cancel event';

  @override
  String get eventGoingLabel => 'Going';

  @override
  String get eventMaybeLabel => 'Maybe';

  @override
  String get friendLoadFailed => 'Could not load friends.';

  @override
  String get friendSendFailed => 'Could not send the request.';

  @override
  String get friendAcceptFailed => 'Could not accept the request.';

  @override
  String get friendDenyFailed => 'Could not deny the request.';

  @override
  String get profileLoadFailed => 'Could not load your profile.';

  @override
  String get profileUpdateFailed => 'Could not update your profile.';

  @override
  String get avatarUpdateFailed => 'Could not update your profile picture.';

  @override
  String get peopleLoadFailed => 'Could not load people.';

  @override
  String get postsLoadFailed => 'Could not load posts.';

  @override
  String get authFailed =>
      'Unable to sign in. Please check your details and try again.';

  @override
  String get appLanguage => 'App language';

  @override
  String get fieldTitle => 'title';

  @override
  String get fieldDetails => 'details';

  @override
  String get fieldContact => 'contact';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loading => 'Loading';

  @override
  String get yourProfilePhoto => 'Your profile photo';

  @override
  String joinEventLabel(String title) {
    return 'Join $title';
  }

  @override
  String acceptFriendLabel(String name) {
    return 'Accept $name';
  }

  @override
  String denyFriendLabel(String name) {
    return 'Deny $name';
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'OpenDoor'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshFriends.
  ///
  /// In en, this message translates to:
  /// **'Refresh friends'**
  String get refreshFriends;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneNumber;

  /// No description provided for @phoneCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with country code'**
  String get phoneCountryCode;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @unknownErrorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Unknown error, try again'**
  String get unknownErrorTryAgain;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account yet? Sign up'**
  String get dontHaveAccount;

  /// No description provided for @checkEmailConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account.'**
  String get checkEmailConfirmation;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @connectToInternet.
  ///
  /// In en, this message translates to:
  /// **'Please connect to the internet.'**
  String get connectToInternet;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @forum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get forum;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get upcomingEvents;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet'**
  String get noUpcomingEvents;

  /// No description provided for @meetNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Meet your neighbors'**
  String get meetNeighbors;

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No people} =1{1 person} other{{count} people}}'**
  String peopleCount(int count);

  /// No description provided for @noRecommendations.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet. Check back soon!'**
  String get noRecommendations;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSent;

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get acceptRequest;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @neighbor.
  ///
  /// In en, this message translates to:
  /// **'Neighbor'**
  String get neighbor;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests.'**
  String get noRequests;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests.'**
  String get noPendingRequests;

  /// No description provided for @myFriends.
  ///
  /// In en, this message translates to:
  /// **'My friends'**
  String get myFriends;

  /// No description provided for @noFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Tap the heart on Home to add people.'**
  String get noFriends;

  /// No description provided for @noPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get noPhoneNumber;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @profileNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Profile not available'**
  String get profileNotAvailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @enterDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Enter your display name'**
  String get enterDisplayName;

  /// No description provided for @interests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interests;

  /// No description provided for @selectInterests.
  ///
  /// In en, this message translates to:
  /// **'Select interests to connect with similar people'**
  String get selectInterests;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @postType.
  ///
  /// In en, this message translates to:
  /// **'Post Type'**
  String get postType;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get offer;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @contactMe.
  ///
  /// In en, this message translates to:
  /// **'Contact me'**
  String get contactMe;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get enterTitle;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get enterDescription;

  /// No description provided for @enterContact.
  ///
  /// In en, this message translates to:
  /// **'Enter how people can contact you'**
  String get enterContact;

  /// No description provided for @publishPost.
  ///
  /// In en, this message translates to:
  /// **'Publish Post'**
  String get publishPost;

  /// No description provided for @unableToCreatePost.
  ///
  /// In en, this message translates to:
  /// **'Unable to create post.'**
  String get unableToCreatePost;

  /// No description provided for @emptyForum.
  ///
  /// In en, this message translates to:
  /// **'No posts yet. Start the conversation!'**
  String get emptyForum;

  /// No description provided for @markPostResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark this post resolved?'**
  String get markPostResolved;

  /// No description provided for @postRemovedFromForum.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the forum.'**
  String get postRemovedFromForum;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolve;

  /// No description provided for @postDetails.
  ///
  /// In en, this message translates to:
  /// **'Post details'**
  String get postDetails;

  /// No description provided for @createdThisPost.
  ///
  /// In en, this message translates to:
  /// **'You created this post'**
  String get createdThisPost;

  /// No description provided for @markResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get markResolved;

  /// No description provided for @failedToResolvePost.
  ///
  /// In en, this message translates to:
  /// **'Unable to resolve post.'**
  String get failedToResolvePost;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @createEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get createEvent;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @where.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get where;

  /// No description provided for @placeHelper.
  ///
  /// In en, this message translates to:
  /// **'Pick a public spot, like a cafe or library.'**
  String get placeHelper;

  /// No description provided for @detailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get detailsOptional;

  /// No description provided for @maxPeople.
  ///
  /// In en, this message translates to:
  /// **'Max people'**
  String get maxPeople;

  /// No description provided for @undoField.
  ///
  /// In en, this message translates to:
  /// **'Undo {field}'**
  String undoField(String field);

  /// No description provided for @redoField.
  ///
  /// In en, this message translates to:
  /// **'Redo {field}'**
  String redoField(String field);

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance:'**
  String get distance;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noEventsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No events on this day yet.'**
  String get noEventsThisDay;

  /// No description provided for @happeningNow.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get happeningNow;

  /// No description provided for @hosting.
  ///
  /// In en, this message translates to:
  /// **'Hosting'**
  String get hosting;

  /// No description provided for @going.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get going;

  /// No description provided for @maybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get maybe;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @eventEnded.
  ///
  /// In en, this message translates to:
  /// **'This event has ended.'**
  String get eventEnded;

  /// No description provided for @hostingGoing.
  ///
  /// In en, this message translates to:
  /// **'You\'re hosting, so you\'re going.'**
  String get hostingGoing;

  /// No description provided for @leaveEvent.
  ///
  /// In en, this message translates to:
  /// **'Leave event'**
  String get leaveEvent;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get addToCalendar;

  /// No description provided for @addedToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Added to Google Calendar.'**
  String get addedToCalendar;

  /// No description provided for @cancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Cancel event'**
  String get cancelEvent;

  /// No description provided for @eventCanceled.
  ///
  /// In en, this message translates to:
  /// **'Event canceled.'**
  String get eventCanceled;

  /// No description provided for @cancelEventForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Cancel this event for everyone?'**
  String get cancelEventForEveryone;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @noOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one yet'**
  String get noOneYet;

  /// No description provided for @eventTypeCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get eventTypeCoffee;

  /// No description provided for @eventTypeStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get eventTypeStudy;

  /// No description provided for @eventTypeFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get eventTypeFood;

  /// No description provided for @eventTypeErrand.
  ///
  /// In en, this message translates to:
  /// **'Errand'**
  String get eventTypeErrand;

  /// No description provided for @eventTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eventTypeOther;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @eventWhen.
  ///
  /// In en, this message translates to:
  /// **'{day}, {start} - {end}'**
  String eventWhen(Object day, Object end, Object start);

  /// No description provided for @distanceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Distance unknown'**
  String get distanceUnknown;

  /// No description provided for @distanceAway.
  ///
  /// In en, this message translates to:
  /// **'{miles} mi away'**
  String distanceAway(double miles);

  /// No description provided for @eventGoing.
  ///
  /// In en, this message translates to:
  /// **'{going} of {max} going'**
  String eventGoing(int going, int max);

  /// No description provided for @anywhere.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get anywhere;

  /// No description provided for @radiusMiles.
  ///
  /// In en, this message translates to:
  /// **'{miles} mi'**
  String radiusMiles(double miles);

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off, so distances are hidden.'**
  String get locationOff;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location to see distances.'**
  String get allowLocation;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked in Settings.'**
  String get locationBlocked;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location.'**
  String get locationFailed;

  /// No description provided for @couldNotFindPlace.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find that place. Try a fuller address or turn on location.'**
  String get couldNotFindPlace;

  /// No description provided for @couldNotLoadEvents.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load events.'**
  String get couldNotLoadEvents;

  /// No description provided for @eventFull.
  ///
  /// In en, this message translates to:
  /// **'This event is full.'**
  String get eventFull;

  /// No description provided for @eventHostCannotLeave.
  ///
  /// In en, this message translates to:
  /// **'Hosts can\'t leave their own event.'**
  String get eventHostCannotLeave;

  /// No description provided for @eventNotHost.
  ///
  /// In en, this message translates to:
  /// **'Only the host can change this event.'**
  String get eventNotHost;

  /// No description provided for @eventInvalidForm.
  ///
  /// In en, this message translates to:
  /// **'Fix the form first.'**
  String get eventInvalidForm;

  /// No description provided for @eventCalendarFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add it to Google Calendar.'**
  String get eventCalendarFailed;

  /// No description provided for @eventSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection.'**
  String get eventSaveFailed;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a title.'**
  String get addTitle;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'The title is too long.'**
  String get titleTooLong;

  /// No description provided for @addWhere.
  ///
  /// In en, this message translates to:
  /// **'Add where it is.'**
  String get addWhere;

  /// No description provided for @detailsTooLong.
  ///
  /// In en, this message translates to:
  /// **'The details are too long.'**
  String get detailsTooLong;

  /// No description provided for @startInFuture.
  ///
  /// In en, this message translates to:
  /// **'Pick a start time in the future.'**
  String get startInFuture;

  /// No description provided for @startWithinDays.
  ///
  /// In en, this message translates to:
  /// **'Pick a day in the next 14 days.'**
  String get startWithinDays;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after the start.'**
  String get endAfterStart;

  /// No description provided for @peopleRange.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 to 20 people.'**
  String get peopleRange;

  /// No description provided for @peopleAlreadyGoing.
  ///
  /// In en, this message translates to:
  /// **'More people are already going.'**
  String get peopleAlreadyGoing;

  /// No description provided for @editTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editTooltip;

  /// No description provided for @cancelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel event'**
  String get cancelTooltip;

  /// No description provided for @eventGoingLabel.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get eventGoingLabel;

  /// No description provided for @eventMaybeLabel.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get eventMaybeLabel;

  /// No description provided for @friendLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load friends.'**
  String get friendLoadFailed;

  /// No description provided for @friendSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request.'**
  String get friendSendFailed;

  /// No description provided for @friendAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not accept the request.'**
  String get friendAcceptFailed;

  /// No description provided for @friendDenyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not deny the request.'**
  String get friendDenyFailed;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get profileLoadFailed;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile.'**
  String get profileUpdateFailed;

  /// No description provided for @avatarUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile picture.'**
  String get avatarUpdateFailed;

  /// No description provided for @peopleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load people.'**
  String get peopleLoadFailed;

  /// No description provided for @postsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load posts.'**
  String get postsLoadFailed;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign in. Please check your details and try again.'**
  String get authFailed;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'title'**
  String get fieldTitle;

  /// No description provided for @fieldDetails.
  ///
  /// In en, this message translates to:
  /// **'details'**
  String get fieldDetails;

  /// No description provided for @fieldContact.
  ///
  /// In en, this message translates to:
  /// **'contact'**
  String get fieldContact;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @yourProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Your profile photo'**
  String get yourProfilePhoto;

  /// No description provided for @joinEventLabel.
  ///
  /// In en, this message translates to:
  /// **'Join {title}'**
  String joinEventLabel(String title);

  /// No description provided for @acceptFriendLabel.
  ///
  /// In en, this message translates to:
  /// **'Accept {name}'**
  String acceptFriendLabel(String name);

  /// No description provided for @denyFriendLabel.
  ///
  /// In en, this message translates to:
  /// **'Deny {name}'**
  String denyFriendLabel(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

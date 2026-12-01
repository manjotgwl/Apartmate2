import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/models/events/event_type.dart';
import 'package:opendoor/models/friends/friend_problem.dart';
import 'package:opendoor/models/forum/forum_problem.dart';
import 'package:opendoor/models/profile/profile_problem.dart';
import 'package:opendoor/models/recommendation/recommendation_problem.dart';
import 'package:opendoor/models/events/rsvp_status.dart';

String eventTypeLabel(AppLocalizations l10n, EventType type) => switch (type) {
  EventType.coffee => l10n.eventTypeCoffee,
  EventType.study => l10n.eventTypeStudy,
  EventType.food => l10n.eventTypeFood,
  EventType.errand => l10n.eventTypeErrand,
  EventType.other => l10n.eventTypeOther,
};

String rsvpLabel(AppLocalizations l10n, RsvpStatus status) => switch (status) {
  RsvpStatus.going => l10n.going,
  RsvpStatus.maybe => l10n.maybe,
};

String forumProblemText(AppLocalizations l10n, ForumProblem problem) =>
    switch (problem) {
      ForumProblem.loadFailed => l10n.postsLoadFailed,
      ForumProblem.createFailed => l10n.unableToCreatePost,
      ForumProblem.resolveFailed => l10n.failedToResolvePost,
    };

String friendProblemText(AppLocalizations l10n, FriendProblem problem) =>
    switch (problem) {
      FriendProblem.loadFailed => l10n.friendLoadFailed,
      FriendProblem.sendFailed => l10n.friendSendFailed,
      FriendProblem.acceptFailed => l10n.friendAcceptFailed,
      FriendProblem.denyFailed => l10n.friendDenyFailed,
    };

String profileProblemText(AppLocalizations l10n, ProfileProblem problem) =>
    switch (problem) {
      ProfileProblem.loadFailed => l10n.profileLoadFailed,
      ProfileProblem.updateFailed => l10n.profileUpdateFailed,
      ProfileProblem.avatarFailed => l10n.avatarUpdateFailed,
    };

String recommendationProblemText(
  AppLocalizations l10n,
  RecommendationProblem problem,
) => switch (problem) {
  RecommendationProblem.loadFailed => l10n.peopleLoadFailed,
};

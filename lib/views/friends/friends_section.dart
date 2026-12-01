import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/friends/friend.dart';
import 'package:opendoor/providers/friends/friend_provider.dart';
import 'package:provider/provider.dart';

/// The friends part of the Profile tab: requests to accept or deny,
/// requests the user is waiting on, and friends with their phone numbers.
class FriendsSection extends StatelessWidget {
  /// Creates the friends section.
  const FriendsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final friends = context.watch<FriendProvider>();
    final l10n = AppLocalizations.of(context)!;
    final busy = friends.isLoading;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.friends,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('refreshFriendsButton'),
                tooltip: l10n.refreshFriends,
                onPressed: busy ? null : friends.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (friends.error != null)
            Text(
              friendProblemText(l10n, friends.error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          _heading(l10n.requests),
          if (friends.requests.isEmpty) Text(l10n.noRequests),
          for (final person in friends.requests)
            _personTile(
              context,
              person,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: Key('accept_${person.userId}'),
                    onPressed: busy
                        ? null
                        : () => friends.accept(person.userId),
                    child: Text(l10n.accept),
                  ),
                  TextButton(
                    key: Key('deny_${person.userId}'),
                    onPressed: busy ? null : () => friends.deny(person.userId),
                    child: Text(l10n.deny),
                  ),
                ],
              ),
            ),
          _heading(l10n.pending),
          if (friends.pending.isEmpty) Text(l10n.noPendingRequests),
          for (final person in friends.pending)
            _personTile(context, person, trailing: Text(l10n.pending)),
          _heading(l10n.myFriends),
          if (friends.friends.isEmpty) Text(l10n.noFriends),
          for (final person in friends.friends)
            _personTile(
              context,
              person,
              subtitle: person.phoneNumber ?? l10n.noPhoneNumber,
            ),
        ],
      ),
    );
  }

  /// A small bold heading above one of the lists.
  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  /// One person with their photo and name.
  Widget _personTile(
    BuildContext context,
    Friend person, {
    String? subtitle,
    Widget? trailing,
  }) {
    final avatarUrl = person.avatarUrl;
    return ListTile(
      key: ValueKey('friend_${person.userId}'),
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
        child: avatarUrl == null ? const Icon(Icons.person) : null,
      ),
      title: Text(
        person.displayName.isEmpty
            ? AppLocalizations.of(context)!.neighbor
            : person.displayName,
      ),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: trailing,
    );
  }
}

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

  /// Builds the Friends heading and the requests, pending, and friends lists.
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
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.friends,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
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
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    enabled: !busy,
                    label: l10n.acceptFriendLabel(_nameOf(l10n, person)),
                    onTap: busy ? null : () => friends.accept(person.userId),
                    child: TextButton(
                      key: Key('accept_${person.userId}'),
                      onPressed: busy
                          ? null
                          : () => friends.accept(person.userId),
                      child: Text(l10n.accept),
                    ),
                  ),
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    enabled: !busy,
                    label: l10n.denyFriendLabel(_nameOf(l10n, person)),
                    onTap: busy ? null : () => friends.deny(person.userId),
                    child: TextButton(
                      key: Key('deny_${person.userId}'),
                      onPressed: busy
                          ? null
                          : () => friends.deny(person.userId),
                      child: Text(l10n.deny),
                    ),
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

  /// A person's name, or "Neighbor" when they haven't set one.
  ///
  /// params:
  /// - l10n: the translated strings
  /// - person: the friend or requester
  String _nameOf(AppLocalizations l10n, Friend person) =>
      person.displayName.isEmpty ? l10n.neighbor : person.displayName;

  /// A small bold heading above one of the lists.
  ///
  /// params:
  /// - text: the heading text
  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// One person with their photo and name.
  ///
  /// params:
  /// - person: who to show
  /// - subtitle: optional line under the name
  /// - trailing: optional widget at the end of the row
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
      // Decorative: the person's name is read as the title.
      leading: ExcludeSemantics(
        child: CircleAvatar(
          backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
          child: avatarUrl == null ? const Icon(Icons.person) : null,
        ),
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

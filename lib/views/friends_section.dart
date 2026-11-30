import 'package:flutter/material.dart';
import 'package:opendoor/models/friend.dart';
import 'package:opendoor/providers/friend_provider.dart';
import 'package:provider/provider.dart';

/// The friends part of the Profile tab: requests to accept or deny,
/// requests the user is waiting on, and friends with their phone numbers.
class FriendsSection extends StatelessWidget {
  /// Creates the friends section.
  const FriendsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final friends = context.watch<FriendProvider>();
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
                  'Friends',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('refreshFriendsButton'),
                tooltip: 'Refresh friends',
                onPressed: busy ? null : friends.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (friends.errorMessage != null)
            Text(
              friends.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          _heading('Requests'),
          if (friends.requests.isEmpty) const Text('No requests.'),
          for (final person in friends.requests)
            _personTile(
              person,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: Key('accept_${person.userId}'),
                    onPressed: busy
                        ? null
                        : () => friends.accept(person.userId),
                    child: const Text('Accept'),
                  ),
                  TextButton(
                    key: Key('deny_${person.userId}'),
                    onPressed: busy ? null : () => friends.deny(person.userId),
                    child: const Text('Deny'),
                  ),
                ],
              ),
            ),
          _heading('Pending'),
          if (friends.pending.isEmpty) const Text('No pending requests.'),
          for (final person in friends.pending)
            _personTile(person, trailing: const Text('Pending')),
          _heading('My friends'),
          if (friends.friends.isEmpty)
            const Text('No friends yet. Tap the heart on Home to add people.'),
          for (final person in friends.friends)
            _personTile(
              person,
              subtitle: person.phoneNumber ?? 'No phone number',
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
  Widget _personTile(Friend person, {String? subtitle, Widget? trailing}) {
    final avatarUrl = person.avatarUrl;
    return ListTile(
      key: ValueKey('friend_${person.userId}'),
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
        child: avatarUrl == null ? const Icon(Icons.person) : null,
      ),
      title: Text(person.displayName.isEmpty ? 'Neighbor' : person.displayName),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: trailing,
    );
  }
}
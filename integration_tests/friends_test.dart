import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/models/friends/friend_problem.dart';
import 'package:opendoor/models/friends/friend_status.dart';
import 'package:opendoor/providers/friends/friend_provider.dart';

import 'test_support/fakes.dart';
import 'test_support/fixtures.dart';

/// Tests for [FriendProvider] using a fake repository.
void main() {
  /// Checks that incoming requests load, and that adding someone who already
  /// asked accepts their request instead of sending a new one.
  test(
    'friend provider loads lists and routes incoming add to accept',
    () async {
      final repository = FakeFriendRepository(
        people: [friend(status: FriendStatus.incoming)],
      );
      final provider = FriendProvider(
        repository: repository,
        currentUserId: currentUserId,
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.requests, hasLength(1));
      await provider.add('user-2');
      expect(repository.acceptCalls, 1);
      expect(repository.sendCalls, 0);
      provider.dispose();
    },
  );

  /// Checks that a failed load sets [FriendProblem.loadFailed] and stops
  /// loading.
  test('friend provider exposes failures and clears loading state', () async {
    final repository = FakeFriendRepository()..error = StateError('offline');
    final provider = FriendProvider(
      repository: repository,
      currentUserId: currentUserId,
    );
    await Future<void>.delayed(Duration.zero);

    expect(provider.error, FriendProblem.loadFailed);
    expect(provider.isLoading, isFalse);
    provider.dispose();
  });
}

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/models/profile/profile_problem.dart';
import 'package:opendoor/providers/profile/profile_provider.dart';
import 'package:opendoor/providers/recommendation/recommendation_provider.dart';

import 'test_support/fakes.dart';
import 'test_support/fixtures.dart';

void main() {
  test(
    'profile update and avatar changes propagate to provider state',
    () async {
      final repository = FakeProfileRepository(
        profiles: [
          profile(),
          profile(id: 'user-2', name: 'Taylor'),
        ],
      );
      final provider = ProfileProvider(repository);

      await provider.loadProfile(currentUserId);
      expect(provider.profile!.displayName, 'Alex');

      await provider.updateProfile(profile(name: 'Updated'));
      expect(provider.profile!.displayName, 'Updated');

      await provider.changeAvatar(Uint8List.fromList([1, 2, 3]));
      expect(provider.profile!.avatarUrl, contains('user-1.jpg'));
      provider.dispose();
    },
  );

  test('profile failures preserve a typed error and finish loading', () async {
    final repository = FakeProfileRepository(profiles: [profile()])
      ..error = StateError('offline');
    final provider = ProfileProvider(repository);

    await provider.loadProfile(currentUserId);
    expect(provider.error, ProfileProblem.loadFailed);
    expect(provider.isLoading, isFalse);
    provider.dispose();
  });

  test('recommendations rank shared interests and support dismissal', () async {
    final repository = FakeProfileRepository(
      profiles: [
        profile(),
        profile(id: 'user-2', name: 'Zoe', interests: const ['Gaming']),
        profile(id: 'user-3', name: 'Ada', interests: const ['Cooking']),
      ],
    );
    final provider = RecommendationProvider(
      repository: repository,
      currentUserId: currentUserId,
    );
    await Future<void>.delayed(Duration.zero);

    expect(provider.recommendations.first.displayName, 'Zoe');
    provider.dismiss('user-2');
    expect(provider.recommendations.first.displayName, 'Ada');
    provider.dispose();
  });
}

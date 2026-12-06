import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/models/profile/profile_problem.dart';
import 'package:opendoor/providers/profile/profile_provider.dart';
import 'package:opendoor/providers/recommendation/recommendation_provider.dart';

import 'test_support/fakes.dart';
import 'test_support/fixtures.dart';

/// Tests for [ProfileProvider] and [RecommendationProvider] using a fake
/// repository.
void main() {
  /// Checks that loading, editing and changing the avatar update the
  /// provider's profile.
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

  /// Checks that a blank profile is filled from the name and phone number
  /// typed at signup, and that the filled values are saved.
  test('profile is filled in from the signup name and phone', () async {
    final repository = FakeProfileRepository(
      profiles: [
        const Profile(
          id: currentUserId,
          displayName: '',
          bio: '',
          interests: [],
        ),
      ],
    );
    final provider = ProfileProvider(repository);

    await provider.loadProfile(
      currentUserId,
      signupName: 'Alex',
      signupPhone: '+12065550100',
    );
    expect(provider.profile!.displayName, 'Alex');
    expect(provider.profile!.phoneNumber, '+12065550100');
    expect(repository.profiles[currentUserId]!.displayName, 'Alex');
    provider.dispose();
  });

  /// Checks that a failed load sets [ProfileProblem.loadFailed] and stops
  /// loading.
  test('profile failures preserve a typed error and finish loading', () async {
    final repository = FakeProfileRepository(profiles: [profile()])
      ..error = StateError('offline');
    final provider = ProfileProvider(repository);

    await provider.loadProfile(currentUserId);
    expect(provider.error, ProfileProblem.loadFailed);
    expect(provider.isLoading, isFalse);
    provider.dispose();
  });

  /// Checks that people with shared interests come first and a dismissed
  /// person is removed from the list.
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

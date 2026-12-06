import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/models/forum/forum_problem.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/providers/forum/forum_provider.dart';

import 'test_support/fakes.dart';
import 'test_support/fixtures.dart';

/// Tests for [ForumProvider] using a fake repository.
void main() {
  /// Checks that creating a post adds it to the list and resolving it removes
  /// it, without reloading.
  test('forum provider inserts and resolves posts without a reload', () async {
    final repository = FakeForumRepository(posts: [post()]);
    final provider = ForumProvider(repository);

    await provider.loadPosts();
    expect(provider.posts, hasLength(1));
    expect(
      await provider.createPost(
        title: 'Offer',
        description: 'A spare item',
        type: PostType.offer,
        contact: '555-0101',
      ),
      isTrue,
    );
    expect(provider.posts.first.title, 'Offer');

    final created = provider.posts.first;
    expect(await provider.resolvePost(created), isTrue);
    expect(provider.posts, isNot(contains(created)));
    provider.dispose();
  });

  /// Checks that failed loads and creates set the matching [ForumProblem] and
  /// leave the loading flags off.
  test(
    'forum provider exposes typed failures and clears loading state',
    () async {
      final repository = FakeForumRepository()..error = StateError('offline');
      final provider = ForumProvider(repository);

      await provider.loadPosts();
      expect(provider.error, ForumProblem.loadFailed);
      expect(provider.isLoading, isFalse);

      expect(
        await provider.createPost(
          title: 'Offer',
          description: 'A spare item',
          type: PostType.offer,
          contact: '555-0101',
        ),
        isFalse,
      );
      expect(provider.error, ForumProblem.createFailed);
      expect(provider.isChanging, isFalse);
      provider.dispose();
    },
  );
}

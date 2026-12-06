import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/providers/forum/forum_provider.dart';
import 'package:opendoor/views/forum/create_post_view.dart';
import 'package:opendoor/views/forum/forum_post_card.dart';
import 'package:opendoor/views/forum/post_detail_view.dart';
import 'package:provider/provider.dart';

/// The forum tab: a refreshable list of open posts with a button to add one.
class ForumView extends StatelessWidget {
  /// The signed-in user's id, used to know which posts they wrote.
  final String currentUserId;

  /// Creates the forum tab.
  ///
  /// params:
  /// - currentUserId: the signed-in user's id
  const ForumView({super.key, required this.currentUserId});

  /// Opens the create post page, sharing the current [ForumProvider].
  void _openCreatePostView(BuildContext context) {
    final provider = context.read<ForumProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const CreatePostView(),
        ),
      ),
    );
  }

  /// Opens the details page for [post], sharing the current [ForumProvider].
  ///
  /// params:
  /// - context: used to read the provider and navigate
  /// - post: the post to show
  void _openPostDetailView(BuildContext context, ForumPost post) {
    final provider = context.read<ForumProvider>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: PostDetailView(post: post, currentUserId: currentUserId),
        ),
      ),
    );
  }

  /// Builds the app bar, post list and new post button.
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ForumProvider>();
    final l10n = AppLocalizations.of(context)!;

    final busy = provider.isLoading || provider.isChanging;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.forum),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: busy ? null : () => provider.loadPosts(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(context, provider),

      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'newPostButton',
        onPressed: busy ? null : () => _openCreatePostView(context),
        label: Text(l10n.newPost),
        icon: const Icon(Icons.add),
      ),
    );
  }

  /// Builds a loader on first load, otherwise the pull-to-refresh list with
  /// any error, an empty message, and the post cards.
  ///
  /// params:
  /// - context: used for localization and theme
  /// - provider: supplies the posts, loading state and error
  Widget _buildBody(BuildContext context, ForumProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    if (provider.isLoading && provider.posts.isEmpty) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }

    final posts = provider.posts;

    return RefreshIndicator(
      onRefresh: provider.loadPosts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        children: [
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  forumProblemText(l10n, provider.error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),

          if (posts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(l10n.emptyForum, textAlign: TextAlign.center),
              ),
            ),

          ...posts.map((post) {
            return ForumPostCard(
              post: post,
              onTap: () {
                _openPostDetailView(context, post);
              },
              key: ValueKey(post.id),
            );
          }),
        ],
      ),
    );
  }
}

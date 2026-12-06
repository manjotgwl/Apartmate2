import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/l10n/formatters.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/providers/forum/forum_provider.dart';
import 'package:opendoor/views/forum/forum_post_card.dart';
import 'package:provider/provider.dart';

/// Full details of one forum post, with a resolve button for its author.
class PostDetailView extends StatelessWidget {
  /// The post being shown.
  final ForumPost post;

  /// The signed-in user's id, used to check if they wrote the post.
  final String currentUserId;

  /// Creates the details page.
  ///
  /// params:
  /// - post: the post to show
  /// - currentUserId: the signed-in user's id
  const PostDetailView({
    super.key,
    required this.post,
    required this.currentUserId,
  });

  /// Asks the author to confirm, then resolves the post and goes back.
  Future<void> _resolvePost(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ForumProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.markPostResolved),
          content: Text(l10n.postRemovedFromForum),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('confirmResolveButton'),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(l10n.resolve),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final success = await provider.resolvePost(post);

    if (!context.mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.error == null
                ? l10n.failedToResolvePost
                : forumProblemText(l10n, provider.error!),
          ),
        ),
      );
    }
  }

  /// Builds the header band, description, contact, and the resolve button
  /// when the user is the author.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ForumProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isOwner = post.authorId == currentUserId;
    final busy = provider.isChanging || provider.isLoading;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        title: Text(l10n.postDetails),
      ),
      body: ListView(
        children: [
          Container(
            color: scheme.primary,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PostTypePill(type: post.type),

                const SizedBox(height: 10),

                Text(
                  post.title,
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  formatPostAge(l10n, post.createdAt),
                  style: TextStyle(color: scheme.onPrimary, fontSize: 13),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                Divider(height: 32, color: scheme.outlineVariant),

                Text(
                  l10n.contact,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: scheme.outline),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.contact_phone_outlined, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SelectableText(
                          post.contact,
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (isOwner) ...[
                  const SizedBox(height: 28),

                  Text(
                    l10n.createdThisPost,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('resolvePostButton'),
                      onPressed: busy ? null : () => _resolvePost(context),
                      child: Text(l10n.markResolved),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

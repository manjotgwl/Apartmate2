import 'package:flutter/material.dart';
import 'package:opendoor/models/forum_post.dart';
import 'package:opendoor/providers/forum_provider.dart';
import 'package:opendoor/views/forum/forum_post_card.dart';
import 'package:provider/provider.dart';

class PostDetailView extends StatelessWidget {
  final ForumPost post;
  final String currentUserId;

  const PostDetailView({
    super.key,
    required this.post,
    required this.currentUserId,
  });

  /// Asks the author to confirm, then resolves the post and goes back.
  Future<void> _resolvePost(BuildContext context) async {
    final provider = context.read<ForumProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Mark this post resolved?'),
          content: const Text('It will be removed from the forum.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirmResolveButton'),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Resolve'),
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
          content: Text(provider.errorMessage ?? 'failed to resolve post'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ForumProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isOwner = post.authorId == currentUserId;
    final busy = provider.isChanging || provider.isLoading;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        title: const Text('Post details'),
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
                  formatPostAge(post.createdAt),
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
                  'Contact',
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
                    'You created this post',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('resolvePostButton'),
                      onPressed: busy ? null : () => _resolvePost(context),
                      child: const Text('Mark resolved'),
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
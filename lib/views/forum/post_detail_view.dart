import 'package:flutter/material.dart';
import 'package:opendoor/models/forum_post.dart';
import 'package:opendoor/providers/forum_provider.dart';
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
    final isOwner = post.authorId == currentUserId;
    final busy = provider.isChanging || provider.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Post Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(label: Text(post.type.name)),

              const SizedBox(height: 16),

              Text(post.title, style: Theme.of(context).textTheme.titleLarge),

              const SizedBox(height: 16),

              Text(
                post.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              const SizedBox(height: 24),

              Text('Contact', style: Theme.of(context).textTheme.titleMedium),

              const SizedBox(height: 4),

              SelectableText(
                post.contact,
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              if (isOwner) ...[
                const SizedBox(height: 32),

                const Text('You created this post'),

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
      ),
    );
  }
}
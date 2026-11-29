import 'package:flutter/material.dart';
import 'package:opendoor/models/forum_post.dart';
import 'package:opendoor/providers/forum_provider.dart';
import 'package:provider/provider.dart';

class PostDetailView extends StatelessWidget {
  final ForumPost post;
  final String currentUserId;

  const new({super.key, required this.post, required this.currentUserId});

  Future<void> _deletePost(BuildContext context) async {
    final provider = context.read<ForumProvider>();

    final confirmed = await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Are you sure you want to delete this post?'),
          content: const Text('deletion cannot be undone'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final success = await provider.deletePost(post);

    if (!context.mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'failed to delete post'),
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
      appBar: AppBar(
        title: const Text('Post Details'),
        actions: [
          if (isOwner && post.status.name == 'open')
            IconButton(
              tooltip: 'Delete Post',
              onPressed: busy ? null : () => _deletePost(context),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(post.type.name)),
                  Chip(label: Text(post.category)),
                  Chip(label: Text(post.status.name)),
                ],
              ),

              const SizedBox(height: 16),

              Text(post.title, style: Theme.of(context).textTheme.bodyLarge),

              const SizedBox(height: 24),

              Text(
                post.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              if (isOwner) const Text('You created this post'),
            ],
          ),
        ),
      ),
    );
  }
}

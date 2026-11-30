import 'package:flutter/material.dart';
import 'package:opendoor/models/forum_post.dart';

class ForumPostCard extends StatelessWidget {
  final ForumPost post;
  final VoidCallback onTap;

  const ForumPostCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(label: Text(post.type.name)),

              const SizedBox(height: 8),

              Text(post.title, style: Theme.of(context).textTheme.titleLarge),

              const SizedBox(height: 8),

              Text('Contact: ${post.contact}'),

              const SizedBox(height: 12),

              Row(
                children: [
                  Text(
                    _formatAge(post.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const Spacer(),

                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAge(DateTime timestamp) {
    final age = DateTime.now().difference(timestamp);

    if (age.inDays > 0) {
      return '${age.inDays}d ago';
    }

    if (age.inHours > 0) {
      return '${age.inHours}h ago';
    }

    if (age.inMinutes > 0) {
      return '${age.inMinutes}m ago';
    }

    return 'Just now';
  }
}
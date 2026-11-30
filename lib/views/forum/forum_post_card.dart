import 'package:flutter/material.dart';
import 'package:opendoor/models/forum_post.dart';
import 'package:opendoor/models/post_type.dart';

/// How long ago a post was made, such as "5h ago".
///
/// params:
/// - timestamp: when the post was made
/// returns: a short age
String formatPostAge(DateTime timestamp) {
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

/// A rounded label saying Request (apricot) or Offer (plum tint).
class PostTypePill extends StatelessWidget {
  /// Whether the post is a request or an offer.
  final PostType type;

  /// Creates the label for [type].
  const PostTypePill({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final request = type == PostType.request;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: request ? scheme.secondary : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        request ? 'Request' : 'Offer',
        style: TextStyle(
          color: request ? scheme.onSecondary : scheme.onPrimaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ForumPostCard extends StatelessWidget {
  final ForumPost post;
  final VoidCallback onTap;

  const ForumPostCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: scheme.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PostTypePill(type: post.type),
                    const Spacer(),
                    Text(
                      formatPostAge(post.createdAt),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  post.title,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  post.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(
                      Icons.contact_phone_outlined,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        post.contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
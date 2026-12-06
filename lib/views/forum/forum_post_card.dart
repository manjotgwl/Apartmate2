import 'package:flutter/material.dart';
import 'package:opendoor/l10n/formatters.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_type.dart';

/// A rounded label saying Request (apricot) or Offer (plum tint).
class PostTypePill extends StatelessWidget {
  /// Whether the post is a request or an offer.
  final PostType type;

  /// Creates the label for [type].
  const PostTypePill({super.key, required this.type});

  /// Builds the colored pill.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final request = type == PostType.request;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: request ? scheme.secondary : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        request ? l10n.request : l10n.offer,
        style: TextStyle(
          color: request ? scheme.onSecondary : scheme.onPrimaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A card in the forum list showing a post's type, age, title, a short
/// description and contact.
class ForumPostCard extends StatelessWidget {
  /// The post shown on the card.
  final ForumPost post;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  /// Creates the card.
  ///
  /// params:
  /// - post: the post to show
  /// - onTap: runs when the card is tapped
  const ForumPostCard({super.key, required this.post, required this.onTap});

  /// Builds the tappable card.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        child: MergeSemantics(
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
                        formatPostAge(l10n, post.createdAt),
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
                        semanticLabel: l10n.contact,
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
      ),
    );
  }
}

import 'package:opendoor/models/forum/post_status.dart';
import 'package:opendoor/models/forum/post_type.dart';

/// A forum post offering or requesting something.
class ForumPost {
  /// Primary key of the post in the forum posts table.
  final String id;

  /// Id of the author, a foreign key into the profiles table.
  final String authorId;

  /// The post's title.
  final String title;

  /// The post's description.
  final String description;

  /// Whether the post is an offer or a request.
  final PostType type;

  /// How readers can reach the poster outside the app, such as a phone
  /// number or an apartment number.
  final String contact;

  /// Whether the post is open, reserved, or closed.
  final PostStatus status;

  /// When the post was created.
  final DateTime createdAt;

  /// When the post was last updated.
  final DateTime updatedAt;

  /// Creates a post from all of its fields.
  const ForumPost({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.type,
    required this.contact,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a post from a map of column names to values.
  ///
  /// params:
  /// - json: the row Supabase returned
  factory ForumPost.fromJson(Map<String, dynamic> json) {
    return ForumPost(
      id: json['id'] as String,
      authorId: json['author_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: PostType.values.byName(json['type'] as String),
      contact: json['contact'] as String? ?? '',
      status: PostStatus.values.byName(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Converts the post to a map of column names to values, with times in
  /// UTC ISO 8601 as the database stores them.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author_id': authorId,
      'title': title,
      'description': description,
      'type': type.name,
      'contact': contact,
      'status': status.name,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}

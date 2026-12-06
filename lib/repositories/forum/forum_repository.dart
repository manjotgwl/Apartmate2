import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes the forum_posts table in Supabase.
class ForumRepository {
  /// The Supabase client used for every query.
  final SupabaseClient _client;

  /// Creates the repository.
  ///
  /// params:
  /// - client: the signed-in Supabase client
  ForumRepository(this._client);

  /// Loads every open post, newest first. Resolved posts are left out.
  ///
  /// returns: the open posts
  Future<List<ForumPost>> getActivePosts() async {
    final data = await _client
        .from('forum_posts')
        .select()
        .eq('status', 'open')
        .order('created_at', ascending: false);

    return data.map(ForumPost.fromJson).toList();
  }

  /// Loads one post.
  ///
  /// params:
  /// - id: the post's id
  /// returns: the post with that id
  Future<ForumPost> getPost(String id) async {
    final data = await _client
        .from('forum_posts')
        .select()
        .eq('id', id)
        .single();

    return ForumPost.fromJson(data);
  }

  /// Loads every post by one user, newest first.
  ///
  /// params:
  /// - id: the author's user id
  /// returns: the author's posts
  Future<List<ForumPost>> getPostsByUser(String id) async {
    final data = await _client
        .from('forum_posts')
        .select()
        .eq('author_id', id)
        .order('created_at', ascending: false);

    return data.map(ForumPost.fromJson).toList();
  }

  /// Saves a new post and returns it as saved.
  ///
  /// params:
  /// - title: the post title
  /// - description: what the poster needs or is offering
  /// - type: offer or request
  /// - contact: how readers can reach the poster outside the app
  /// returns: the saved post
  Future<ForumPost> createPost({
    required String title,
    required String description,
    required PostType type,
    required String contact,
  }) async {
    final data = await _client
        .from('forum_posts')
        .insert({
          'title': title,
          'description': description,
          'type': type.name,
          'contact': contact,
        })
        .select()
        .single();

    return ForumPost.fromJson(data);
  }

  /// Marks the author's post resolved, so it no longer shows in the forum.
  ///
  /// params:
  /// - id: the post's id
  Future<void> resolvePost(String id) async {
    await _client
        .from('forum_posts')
        .update({'status': 'closed'})
        .eq('id', id)
        .select('id')
        .single();
  }
}

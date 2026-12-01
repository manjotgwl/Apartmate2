import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForumRepository {
  final SupabaseClient _client;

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

  // Returns a ForumPost with the given id
  Future<ForumPost> getPost(String id) async {
    final data = await _client
        .from('forum_posts')
        .select()
        .eq('id', id)
        .single();

    return ForumPost.fromJson(data);
  }

  // Returns a List of Forum Posts by a user specified by their id.
  // Returned list is ordered by creation date, descending.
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

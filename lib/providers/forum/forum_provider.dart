import 'package:flutter/foundation.dart';
import 'package:opendoor/models/forum/forum_post.dart';
import 'package:opendoor/models/forum/forum_problem.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/repositories/forum/forum_repository.dart';

/// Handles fetching, creating and resolving forum posts from the database.
/// Notifies listening widgets when data changes and when a rebuild is needed.
class ForumProvider extends ChangeNotifier {
  /// Reads and writes the forum_posts table.
  final ForumRepository _repository;

  /// Local copy of the open posts, newest first.
  List<ForumPost> _posts = [];

  /// Whether posts are loading.
  bool _isLoading = false;

  /// Whether a post is being created or resolved.
  bool _isChanging = false;

  /// Why the last action failed, or null if it worked.
  ForumProblem? _error;

  /// Whether this provider has been disposed.
  bool _disposed = false;

  /// Creates the provider.
  ///
  /// params:
  /// - repository: reads and writes forum posts in Supabase
  ForumProvider(this._repository);

  /// The open posts, newest first.
  List<ForumPost> get posts => List.unmodifiable(_posts);

  /// Whether posts are loading.
  bool get isLoading => _isLoading;

  /// Whether a post is being created or resolved.
  bool get isChanging => _isChanging;

  /// Why the last action failed, or null if it worked.
  ForumProblem? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Notifies listeners unless the provider was already disposed.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Returns a List of Forum Posts for a specific user.
  ///
  /// params:
  /// - id: the user's id
  Future<List<ForumPost>> getPostsByUser(String id) async {
    return await _repository.getPostsByUser(id);
  }

  /// Loads every open post, newest first.
  Future<void> loadPosts() async {
    if (isChanging || isLoading) {
      return;
    }

    _isLoading = true;
    _error = null;
    _notify();

    try {
      _posts = await _repository.getActivePosts();
    } catch (e) {
      _error = ForumProblem.loadFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Creates a post and puts it at the top of the forum.
  ///
  /// params:
  /// - title: the post title
  /// - description: what the poster needs or is offering
  /// - type: offer or request
  /// - contact: how readers can reach the poster outside the app
  /// returns: whether it was saved
  Future<bool> createPost({
    required String title,
    required String description,
    required PostType type,
    required String contact,
  }) async {
    if (isChanging || isLoading) {
      return false;
    }

    _isChanging = true;
    _error = null;
    _notify();

    try {
      final ForumPost post = await _repository.createPost(
        title: title,
        description: description,
        type: type,
        contact: contact,
      );

      _posts.insert(0, post);
      return true;
    } catch (e) {
      _error = ForumProblem.createFailed;
      return false;
    } finally {
      _isChanging = false;
      _notify();
    }
  }

  /// Marks the author's post resolved and takes it off the forum.
  ///
  /// params:
  /// - post: the post to resolve
  /// returns: whether it worked
  Future<bool> resolvePost(ForumPost post) async {
    if (isChanging || isLoading) {
      return false;
    }

    _isChanging = true;
    _error = null;
    _notify();

    try {
      await _repository.resolvePost(post.id);
      _posts.removeWhere((elem) => elem.id == post.id);
      return true;
    } catch (e) {
      _error = ForumProblem.resolveFailed;
      return false;
    } finally {
      _isChanging = false;
      _notify();
    }
  }
}

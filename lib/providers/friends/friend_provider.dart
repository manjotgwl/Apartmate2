import 'package:flutter/foundation.dart';
import 'package:opendoor/models/friends/friend.dart';
import 'package:opendoor/models/friends/friend_problem.dart';
import 'package:opendoor/models/friends/friend_status.dart';
import 'package:opendoor/repositories/friends/friend_repository.dart';

/// Holds the user's friend requests and friends for the Home heart
/// button and the Profile tab's lists.
class FriendProvider extends ChangeNotifier {
  /// Reads and writes friend requests in Supabase.
  final FriendRepository _repository;

  /// The signed-in user's id.
  final String currentUserId;

  /// Everyone the user has a request or friendship with.
  List<Friend> _people = [];

  /// Whether requests and friends are loading or changing.
  bool _isLoading = false;

  /// Why the last action failed, or null if it worked.
  FriendProblem? _error;

  /// Whether this provider has been disposed.
  bool _disposed = false;

  /// Creates the provider and loads the user's requests and friends.
  ///
  /// params:
  /// - repository: reads and writes friend requests in Supabase
  /// - currentUserId: the signed-in user's id
  FriendProvider({required this._repository, required this.currentUserId}) {
    load();
  }

  /// Whether requests and friends are loading.
  bool get isLoading => _isLoading;

  /// Why the last action failed, or null if it worked.
  FriendProblem? get error => _error;

  /// Requests other people sent the user.
  List<Friend> get requests => _withStatus(FriendStatus.incoming);

  /// Requests the user sent that haven't been answered.
  List<Friend> get pending => _withStatus(FriendStatus.outgoing);

  /// The user's friends.
  List<Friend> get friends => _withStatus(FriendStatus.friends);

  /// Where the user stands with someone, or null if neither has asked.
  ///
  /// params:
  /// - userId: the other person's id
  FriendStatus? statusWith(String userId) {
    for (final person in _people) {
      if (person.userId == userId) {
        return person.status;
      }
    }
    return null;
  }

  /// Loads the user's requests and friends.
  Future<void> load() async {
    await _run(() async {
      _people = await _repository.fetchAll(currentUserId);
    }, FriendProblem.loadFailed);
  }

  /// Adds someone as a friend from Home. If they already sent the user
  /// a request, this accepts it instead of sending a second one.
  ///
  /// params:
  /// - userId: the person to add
  Future<void> add(String userId) async {
    if (statusWith(userId) == FriendStatus.incoming) {
      return accept(userId);
    }
    await _run(() => _repository.sendRequest(userId), FriendProblem.sendFailed);
    await load();
  }

  /// Accepts a request someone sent the user.
  ///
  /// params:
  /// - userId: the person who sent it
  Future<void> accept(String userId) async {
    await _run(
      () => _repository.accept(userId, currentUserId),
      FriendProblem.acceptFailed,
    );
    await load();
  }

  /// Denies a request someone sent the user.
  ///
  /// params:
  /// - userId: the person who sent it
  Future<void> deny(String userId) async {
    await _run(
      () => _repository.deny(userId, currentUserId),
      FriendProblem.denyFailed,
    );
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// The people the user has a given kind of relationship with.
  ///
  /// params:
  /// - status: incoming, outgoing, or friends
  List<Friend> _withStatus(FriendStatus status) =>
      _people.where((person) => person.status == status).toList();

  /// Runs a repository action with the loading flag on, recording
  /// [failure] if it throws.
  ///
  /// params:
  /// - action: the repository call to run
  /// - failure: the problem to show if it fails
  Future<void> _run(
    Future<void> Function() action,
    FriendProblem failure,
  ) async {
    _isLoading = true;
    _error = null;
    _notify();
    try {
      await action();
    } catch (_) {
      _error = failure;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Notifies listeners unless the provider was already disposed.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}

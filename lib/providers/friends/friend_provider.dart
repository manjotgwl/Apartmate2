import 'package:flutter/foundation.dart';
import 'package:opendoor/models/friends/friend.dart';
import 'package:opendoor/models/friends/friend_problem.dart';
import 'package:opendoor/models/friends/friend_status.dart';
import 'package:opendoor/repositories/friends/friend_repository.dart';

/// Holds the user's friend requests and friends for the Home heart
/// button and the Profile tab's lists.
class FriendProvider extends ChangeNotifier {
  final FriendRepository _repository;

  /// The signed-in user's id.
  final String currentUserId;

  List<Friend> _people = [];
  bool _isLoading = false;
  FriendProblem? _error;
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

  List<Friend> _withStatus(FriendStatus status) =>
      _people.where((person) => person.status == status).toList();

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

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}

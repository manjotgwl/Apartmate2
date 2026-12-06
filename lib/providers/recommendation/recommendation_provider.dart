import 'package:flutter/foundation.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/models/recommendation/recommendation_problem.dart';
import 'package:opendoor/repositories/profile/profile_repository.dart';

/// Picks the people shown in the Home screen's "Meet your neighbors"
/// deck: up to [maxShown] other users, with the people who share the
/// most interests with the signed-in user first.
class RecommendationProvider extends ChangeNotifier {
  /// Most people shown in the deck at once.
  static const int maxShown = 10;

  /// Reads profiles from Supabase.
  final ProfileRepository _repository;

  /// The signed-in user's id.
  final String currentUserId;

  /// Every other user, most shared interests first.
  List<Profile> _ranked = [];

  /// The signed-in user's interests.
  Set<String> _myInterests = {};

  /// Ids of people the user skipped since the app started.
  final Set<String> _skippedIds = {};

  /// Whether the deck is loading.
  bool _isLoading = false;

  /// Why the last load failed, or null if it worked.
  RecommendationProblem? _error;

  /// Whether this provider has been disposed.
  bool _disposed = false;

  /// Creates the provider and loads the deck.
  ///
  /// params:
  /// - repository: reads profiles from Supabase
  /// - currentUserId: the signed-in user's id
  RecommendationProvider({
    required this._repository,
    required this.currentUserId,
  }) {
    load();
  }

  /// Whether the deck is loading.
  bool get isLoading => _isLoading;

  /// Why the last load failed, or null if it worked.
  RecommendationProblem? get error => _error;

  /// Up to [maxShown] people the user hasn't skipped, most shared
  /// interests first.
  List<Profile> get recommendations => _ranked
      .where((profile) => !_skippedIds.contains(profile.id))
      .take(maxShown)
      .toList();

  /// The interests [profile] has in common with the signed-in user.
  ///
  /// params:
  /// - profile: the other user's profile
  List<String> sharedInterests(Profile profile) =>
      profile.interests.where(_myInterests.contains).toList();

  /// Loads the user's interests and everyone else's profile, then ranks
  /// them by shared interests, using names to break ties.
  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _notify();
    try {
      final me = await _repository.getProfile(currentUserId);
      _myInterests = me.interests.toSet();
      final others = await _repository.getRecommendationProfiles(currentUserId);
      others.sort((a, b) {
        final byShared = sharedInterests(b).length
            .compareTo(sharedInterests(a).length);
        return byShared != 0
            ? byShared
            : a.displayName.compareTo(b.displayName);
      });
      _ranked = others;
    } catch (_) {
      _error = RecommendationProblem.loadFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Hides a person until the app restarts, letting the next person in.
  ///
  /// params:
  /// - profileId: the id of the person to hide
  void dismiss(String profileId) {
    _skippedIds.add(profileId);
    _notify();
  }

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
}

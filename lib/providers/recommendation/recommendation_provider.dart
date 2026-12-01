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

  final ProfileRepository _repository;

  /// The signed-in user's id.
  final String currentUserId;

  List<Profile> _ranked = [];
  Set<String> _myInterests = {};
  final Set<String> _skippedIds = {};
  bool _isLoading = false;
  RecommendationProblem? _error;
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
  void dismiss(String profileId) {
    _skippedIds.add(profileId);
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}

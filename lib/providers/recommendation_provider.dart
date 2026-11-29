import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:opendoor/models/profile.dart';
import 'package:opendoor/repositories/profile_repository.dart';

/// Loads and orders profiles for the Home screen's swipeable recommendation deck.
/// Coordinates are used only to order results; the provider does not upload them.
class RecommendationProvider extends ChangeNotifier {
  static const double _earthRadiusMiles = 3958.8;

  final ProfileRepository _repository;
  final String currentUserId;

  List<Profile> _profiles = [];
  final Set<String> _dismissedIds = {};
  bool _isLoading = false;
  String? _errorMessage;
  double? _latitude;
  double? _longitude;
  bool _disposed = false;

  RecommendationProvider({
    required ProfileRepository repository,
    required this.currentUserId,
  }) : _repository = repository {
    load();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Profiles in nearest-first order when both sides have coordinates.
  List<Profile> get recommendations => List.unmodifiable(
        _profiles.where((profile) => !_dismissedIds.contains(profile.id)),
      );

  Profile? get currentRecommendation =>
      recommendations.isEmpty ? null : recommendations.first;

  /// Approximate distance to a profile, or null when either location is unknown.
  double? distanceMilesTo(Profile profile) {
    final lat = _latitude;
    final lng = _longitude;
    if (lat == null || lng == null) return null;
    final miles = _distanceTo(profile, lat, lng);
    return miles == null ? null : (miles * 10).round() / 10;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      _profiles = await _repository.getRecommendationProfiles(currentUserId);
      _sortByDistance();
    } catch (_) {
      _errorMessage = 'Could not load recommendations';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Supplies the viewer's position and reorders the deck locally.
  void setViewerLocation({
    required double? latitude,
    required double? longitude,
  }) {
    _latitude = latitude;
    _longitude = longitude;
    _sortByDistance();
    _notify();
  }

  /// Removes the current card from this session's deck.
  void dismiss(String profileId) {
    _dismissedIds.add(profileId);
    _notify();
  }

  void resetDeck() {
    _dismissedIds.clear();
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _sortByDistance() {
    final lat = _latitude;
    final lng = _longitude;
    if (lat == null || lng == null) return;
    _profiles.sort((a, b) {
      final distanceA = _distanceTo(a, lat, lng);
      final distanceB = _distanceTo(b, lat, lng);
      if (distanceA == null) return distanceB == null ? 0 : 1;
      if (distanceB == null) return -1;
      return distanceA.compareTo(distanceB);
    });
  }

  double? _distanceTo(Profile profile, double lat, double lng) {
    final otherLat = profile.latitude;
    final otherLng = profile.longitude;
    if (otherLat == null || otherLng == null) return null;
    final latDelta = _radians(otherLat - lat);
    final lngDelta = _radians(otherLng - lng);
    final a = math.pow(math.sin(latDelta / 2), 2) +
        math.cos(_radians(lat)) *
            math.cos(_radians(otherLat)) *
            math.pow(math.sin(lngDelta / 2), 2);
    return 2 * _earthRadiusMiles * math.asin(math.sqrt(a));
  }

  double _radians(double degrees) => degrees * math.pi / 180;

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}

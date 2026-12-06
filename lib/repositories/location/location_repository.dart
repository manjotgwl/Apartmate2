import 'package:geocoding/geocoding.dart' show Geocoding;
import 'package:geolocator/geolocator.dart';

/// A latitude and longitude pair.
typedef Coordinates = ({double latitude, double longitude});

/// Whether the app is allowed to use the phone's location.
enum LocationAccess {
  /// The user allowed location while using the app, or always.
  granted,

  /// The user said no, but the app can ask again.
  denied,

  /// The user said no permanently, so only Settings can change it.
  deniedForever,
}

/// Talks to the phone's GPS through geolocator and turns place names
/// into coordinates through geocoding. LocationProvider uses it so
/// tests can pass in a fake one.
class LocationRepository {
  /// How long to wait for a GPS reading before giving up.
  static const Duration readingTimeLimit = Duration(seconds: 10);

  /// How far the phone has to move, in meters, before a new reading.
  static const int updateDistanceMeters = 100;

  /// Whether location services are turned on.
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  /// Whether the app may use location, without asking the user.
  Future<LocationAccess> checkAccess() async =>
      _toAccess(await Geolocator.checkPermission());

  /// Shows the location permission prompt.
  Future<LocationAccess> requestAccess() async =>
      _toAccess(await Geolocator.requestPermission());

  /// Gets one GPS reading.
  ///
  /// returns: the phone's coordinates
  /// throws if the reading fails or takes longer than [readingTimeLimit]
  Future<Coordinates> currentPosition() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: readingTimeLimit,
      ),
    );
    return (latitude: position.latitude, longitude: position.longitude);
  }

  /// Sends a new reading each time the phone moves
  /// [updateDistanceMeters].
  Stream<Coordinates> positionUpdates() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: updateDistanceMeters,
      ),
    ).map(
      (position) =>
          (latitude: position.latitude, longitude: position.longitude),
    );
  }

  /// Turns a place name into coordinates using the phone's own lookup.
  ///
  /// params:
  /// - placeName: what the host typed, such as "Cafe Allegro, Seattle"
  /// returns: the first match, or null if nothing matched
  /// throws if the phone's lookup fails or finds no match
  Future<Coordinates?> lookUpPlace(String placeName) async {
    if (placeName.isEmpty) {
      return null;
    }
    final matches = await Geocoding().locationFromAddress(placeName);
    if (matches.isEmpty) {
      return null;
    }
    return (
      latitude: matches.first.latitude,
      longitude: matches.first.longitude,
    );
  }

  /// Opens this app's page in the phone's Settings.
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  /// Opens the phone's location settings.
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Turns geolocator's permission into a [LocationAccess].
  ///
  /// params:
  /// - permission: the permission geolocator reported
  LocationAccess _toAccess(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      _ => LocationAccess.denied,
    };
  }
}

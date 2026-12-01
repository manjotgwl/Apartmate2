// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:opendoor/providers/location/location_provider.dart';
import 'package:opendoor/providers/shared/locale_provider.dart';

import 'test_support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('locale preference survives provider reconstruction', () async {
    final preferences = await SharedPreferences.getInstance();
    final first = LocaleProvider(preferences);

    await first.setLocale(const Locale('es'));
    final second = LocaleProvider(preferences);

    expect(second.locale, const Locale('es'));
    await second.setLocale(null);
    expect(LocaleProvider(preferences).locale, isNull);
  });

  test('unsupported persisted locale falls back to system', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'fr'});
    final preferences = await SharedPreferences.getInstance();
    expect(LocaleProvider(preferences).locale, isNull);
  });

  test(
    'location provider handles disabled service and successful updates',
    () async {
      final repository = FakeLocationRepository()..serviceEnabled = false;
      final provider = LocationProvider(repository);
      await Future<void>.delayed(Duration.zero);
      expect(provider.status.name, 'serviceOff');

      await provider.refresh();
      repository.serviceEnabled = true;
      await provider.refresh();
      expect(provider.hasLocation, isTrue);
      expect(provider.approximateLatitude, 47.6);

      repository.updates.add((latitude: 48.0, longitude: -123.0));
      await Future<void>.delayed(Duration.zero);
      expect(provider.latitude, 48.0);
      provider.dispose();
      await repository.dispose();
    },
  );

  test(
    'place lookup falls back to current coordinates and reports no position',
    () async {
      final repository = FakeLocationRepository();
      final provider = LocationProvider(repository);
      await Future<void>.delayed(Duration.zero);

      final fallback = await provider.coordinatesFor('unknown place');
      expect(fallback, (latitude: 47.6, longitude: -122.3));

      repository.positionError = StateError('GPS unavailable');
      await provider.refresh();
      expect(provider.status.name, 'failed');
      provider.dispose();
      await repository.dispose();
    },
  );
}

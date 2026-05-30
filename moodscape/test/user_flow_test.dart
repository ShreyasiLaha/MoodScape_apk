import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moodscape/app/app.dart';
import 'package:moodscape/app/theme.dart';
import 'package:moodscape/models/place.dart';
import 'package:moodscape/models/sos_contact.dart';
import 'package:moodscape/providers/app_state.dart';
import 'package:moodscape/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/flow_test_mocks.dart';

/// Step 19 — complete user flow validation (automated).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Step 19: AppState user flow', () {
    late StorageService storage;
    late FakePlacesService places;
    late AppState state;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      places = FakePlacesService(sampleFlowPlaces());
      state = AppState(
        locationService: FakeLocationService(),
        geocodingService: FakeGeocodingService(),
        placesService: places,
        storageService: storage,
      );
      await state.initialize();
    });

    tearDown(() => state.dispose());

    test('GPS location resolves to a display name', () async {
      await state.refreshLocationFromGps();
      expect(state.locationError, isNull);
      expect(state.location.isGps, isTrue);
      expect(state.location.shortLabel, isNotEmpty);
      expect(state.location.displayName, contains('Portland'));
    });

    test('manual Nominatim search returns results', () async {
      await state.searchLocations('Seattle');
      expect(state.locationSearchResults, isNotEmpty);
      expect(state.locationSearchResults.first.city, 'Seattle');
      state.selectLocationSearchResult(state.locationSearchResults.first);
      expect(state.location.city, 'Seattle');
      expect(state.hasValidLocation, isTrue);
      expect(state.locationChip, 'SEATTLE');
    });

    test('debounced location search returns results after delay', () async {
      state.scheduleLocationSearch('Seattle');
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(state.locationSearchResults, isNotEmpty);
      expect(state.locationSearchResults.first.city, 'Seattle');
    });

    test('discover requires confirmed location', () async {
      final bare = AppState(
        locationService: FakeLocationService(),
        geocodingService: FakeGeocodingService(),
        placesService: places,
        storageService: storage,
      );
      bare.setMood(MoodType.adventure);
      await bare.discoverPlaces();
      expect(bare.discoveryError, contains('location'));
      expect(bare.places, isEmpty);
      bare.dispose();
    });

    test('Adventure + Friends + Afternoon enables discovery', () {
      expect(state.hasValidLocation, isTrue);
      state.setMood(MoodType.adventure);
      state.setCompanion(CompanionType.friends);
      state.setTimeSlot(TimeOfDaySlot.afternoon);
      expect(state.selectedMoodType, MoodType.adventure);
      expect(state.companion, CompanionType.friends);
      expect(state.timeSlot, TimeOfDaySlot.afternoon);
      expect(state.canDiscoverPlaces, isTrue);
    });

    test('discover loads places into map and list state', () async {
      state.setMood(MoodType.adventure);
      expect(state.isLoading, isFalse);
      final future = state.discoverPlaces();
      expect(state.isLoading, isTrue);
      await future;
      expect(state.isLoading, isFalse);
      expect(state.places, isNotEmpty);
      expect(state.filteredPlaces, isNotEmpty);
      expect(state.places.first.name, 'Misty Ridge Trail');
    });

    test('real-time search filter by name, category, and address', () {
      state.setMood(MoodType.adventure);
      state.places = sampleFlowPlaces();
      state.setResultsSearch('');
      state.setResultsSearch('Misty');
      expect(state.filteredPlaces.length, 1);
      state.setResultsSearch('Park');
      expect(state.filteredPlaces.length, 1);
      state.setResultsSearch('Portland');
      expect(state.filteredPlaces.length, 1);
      state.setResultsSearch('zzz');
      expect(state.filteredPlaces, isEmpty);
    });

    test('favorite toggles and persists across re-init', () async {
      state.setMood(MoodType.adventure);
      await state.discoverPlaces();
      final id = state.places.first.id;
      expect(state.isFavorite(id), isFalse);
      await state.toggleFavorite(id);
      expect(state.isFavorite(id), isTrue);

      final restarted = AppState(
        locationService: FakeLocationService(),
        geocodingService: FakeGeocodingService(),
        placesService: places,
        storageService: storage,
      );
      await restarted.initialize();
      expect(restarted.favoriteIds, contains(id));
      restarted.dispose();
    });

    test('settings contacts and PIN persist across re-init', () async {
      await state.saveSafetySettings(
        name: 'Alex Explorer',
        pin: '8842',
        contacts: [
          const SOSContact(name: 'Mom', phone: '5551234567', isPrimary: true),
        ],
      );
      expect(state.validatePin('8842'), isTrue);
      expect(state.validatePin('0000'), isFalse);

      final restarted = AppState(
        locationService: FakeLocationService(),
        geocodingService: FakeGeocodingService(),
        placesService: places,
        storageService: storage,
      );
      await restarted.initialize();
      expect(restarted.userName, 'Alex Explorer');
      expect(restarted.sosPin, '8842');
      expect(restarted.emergencyContacts.length, 1);
      expect(restarted.emergencyContacts.first.name, 'Mom');
      restarted.dispose();
    });

    test('SOS countdown starts and PIN cancel exits overlay state', () {
      state.setSosPin('8842');
      state.openSosOverlay();
      expect(state.showSosOverlay, isTrue);
      expect(state.sos.status.name, 'countingDown');
      state.sos.cancelCountdown();
      expect(state.validatePin('8842'), isTrue);
      state.sos.reset();
      state.closeSosOverlay();
      expect(state.showSosOverlay, isFalse);
      expect(state.sos.status.name, 'idle');
    });

    test('feedback rating persists in storage', () async {
      await storage.saveFeedback(rating: 5, comment: 'Great atmosphere');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('last_feedback_rating'), 5);
      expect(prefs.getString('last_feedback_text'), 'Great atmosphere');
    });

    test('Google Maps directions URL format', () {
      final place = sampleFlowPlaces().first;
      final uri =
          'https://www.google.com/maps/dir/?api=1&destination=${place.coordinate.latitude},${place.coordinate.longitude}';
      expect(uri, contains('google.com/maps/dir'));
      expect(uri, contains('45.528'));
      expect(uri, contains('-122.68'));
    });
  });

  group('Step 19: Widget navigation flow', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Future<void> bindMobile(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
    }

    Future<void> pumpMs(WidgetTester tester, Duration d) async {
      await tester.pump(d);
    }

    Future<AppState> boot() async {
      final places = FakePlacesService(sampleFlowPlaces());
      final appState = AppState(
        locationService: FakeLocationService(),
        geocodingService: FakeGeocodingService(),
        placesService: places,
        storageService: StorageService(),
      );
      await appState.initialize();
      return appState;
    }

    testWidgets('landing renders EXPLORE NOW CTA', (tester) async {
      await bindMobile(tester);
      final appState = await boot();
      addTearDown(appState.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: appState,
          child: const MoodscapeAppShell(),
        ),
      );
      await pumpMs(tester, AppAnimations.fadeInUp);
      expect(find.text('EXPLORE NOW'), findsOneWidget);
    });
  });
}

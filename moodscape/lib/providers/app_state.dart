import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/location_data.dart';
import '../models/place.dart';
import '../models/sos_contact.dart';
import '../models/user_settings.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/places_service.dart';
import '../services/sos_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/debounce.dart';
import '../utils/mood_mapper.dart';

/// Central application state for MoodScape (Phase 2 architecture).
class AppState extends ChangeNotifier {
  AppState({
    LocationService? locationService,
    GeocodingService? geocodingService,
    PlacesService? placesService,
    StorageService? storageService,
    SosService? sosService,
  })  : _location = locationService ?? LocationService(),
        _geocoding = geocodingService ?? GeocodingService(),
        _places = placesService ?? PlacesService(),
        _storage = storageService ?? StorageService(),
        sos = sosService ?? SosService() {
    selectedMood = null;
    selectedCompanion = CompanionType.partner.label;
    selectedTime = TimeOfDaySlot.afternoon.label;
    selectedLocation = null;
  }

  bool _locationConfirmed = false;

  final LocationService _location;
  final GeocodingService _geocoding;
  final PlacesService _places;
  final StorageService _storage;
  final SosService sos;

  // --- Selection state (Step 5) ---
  String? selectedMood;
  String? selectedCompanion;
  String? selectedTime;
  LocationData? selectedLocation;

  List<Place> places = [];
  List<Place> filteredPlaces = [];
  String resultsSearchQuery = '';
  Place? selectedResultPlace;

  Set<String> favoriteIds = {};
  List<String> favoriteVisitOrder = [];
  String userName = 'Explorer';
  List<SOSContact> emergencyContacts = const [];
  String? sosPin;

  bool isLoading = false;
  String? error;
  String? discoveryError;
  bool showingOfflineResults = false;
  bool isDiscoveryRetrying = false;
  int _discoveryRetryAttempt = 0;

  bool showSosOverlay = false;
  bool showSettingsOverlay = false;
  bool showFeedbackOverlay = false;

  bool initialized = false;
  bool isLocating = false;
  bool isSearchingLocation = false;
  List<LocationData> locationSearchResults = [];
  String? locationError;

  final _locationSearchDebouncer = Debouncer(
    duration: const Duration(milliseconds: AppConstants.locationSearchDebounceMs),
  );
  int _locationSearchGeneration = 0;
  Future<void>? _discoverInFlight;

  // --- Lifecycle ---

  Future<void> initialize() async {
    final settings = await _storage.loadSettings();
    emergencyContacts = List<SOSContact>.from(settings.contacts);
    final pin = settings.safetyPin.trim();
    sosPin = pin.length >= 4 ? pin : AppConstants.defaultSafetyPin;
    favoriteIds = await _storage.loadBookmarks();
    favoriteVisitOrder = await _storage.loadFavoriteVisitOrder();
    final cachedPlaces = await _storage.loadPlacesCache();
    _places.seedRegistry(cachedPlaces);
    userName = await _storage.loadUserName();
    initialized = true;
    notifyListeners();
    await refreshLocationFromGps(silent: true);
  }

  // --- Overlays ---

  void openSosOverlay() {
    showSosOverlay = true;
    showSettingsOverlay = false;
    showFeedbackOverlay = false;
    sos.configure(contacts: emergencyContacts, location: location);
    sos.reset();
    sos.startCountdown();
    notifyListeners();
  }

  void closeSosOverlay() {
    showSosOverlay = false;
    sos.reset();
    notifyListeners();
  }

  void openSettingsOverlay() {
    showSettingsOverlay = true;
    showFeedbackOverlay = false;
    notifyListeners();
  }

  void closeSettingsOverlay() {
    showSettingsOverlay = false;
    notifyListeners();
  }

  void openFeedbackOverlay() {
    showFeedbackOverlay = true;
    showSettingsOverlay = false;
    notifyListeners();
  }

  void closeFeedbackOverlay() {
    showFeedbackOverlay = false;
    notifyListeners();
  }

  // --- Selection setters ---

  void setSelectedMood(String? mood) {
    selectedMood = mood;
    _recomputeFilteredPlaces();
    notifyListeners();
  }

  void setSelectedCompanion(String? companion) {
    selectedCompanion = companion;
    notifyListeners();
  }

  void setSelectedTime(String? time) {
    selectedTime = time;
    notifyListeners();
  }

  void setSelectedLocation(LocationData? location, {bool confirmed = true}) {
    selectedLocation = location;
    _locationConfirmed = confirmed && location != null;
    locationError = null;
    locationSearchResults = [];
    notifyListeners();
  }

  void clearSelectedLocation() {
    selectedLocation = null;
    _locationConfirmed = false;
    locationError = null;
    locationSearchResults = [];
    notifyListeners();
  }

  void _confirmLocation(LocationData location) {
    selectedLocation = location;
    _locationConfirmed = true;
    locationError = null;
    locationSearchResults = [];
  }

  void setUserName(String name) {
    userName = name;
    notifyListeners();
  }

  void setEmergencyContacts(List<SOSContact> contacts) {
    emergencyContacts = List<SOSContact>.from(contacts);
    notifyListeners();
  }

  void setSosPin(String? pin) {
    sosPin = pin;
    notifyListeners();
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  void clearLocationError() {
    locationError = null;
    notifyListeners();
  }

  void clearLocationSearch() {
    _locationSearchDebouncer.cancel();
    _locationSearchGeneration++;
    locationSearchResults = [];
    isSearchingLocation = false;
    notifyListeners();
  }

  /// Debounced Nominatim search (see [AppConstants.locationSearchDebounceMs]).
  void scheduleLocationSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      clearLocationSearch();
      return;
    }
    _locationSearchDebouncer.run(() => searchLocations(trimmed));
  }

  void cancelPendingLocationSearch() {
    _locationSearchDebouncer.cancel();
    _locationSearchGeneration++;
  }

  // --- Location ---

  Future<void> refreshLocationFromGps({bool silent = false}) async {
    if (!silent) {
      isLocating = true;
      locationError = null;
      notifyListeners();
    }
    try {
      final gps = await _location.getCurrentLocation();
      final resolved = await _geocoding.reverseGeocode(gps.latLng);
      _confirmLocation(resolved);
    } on LocationPermissionDenied catch (e) {
      if (!silent) locationError = e.message;
    } on LocationServicesDisabled catch (e) {
      if (!silent) locationError = e.message;
    } on LocationGpsUnavailable catch (e) {
      if (!silent) locationError = e.message;
    } on GeocodingException catch (e) {
      if (!silent) locationError = e.message;
    } catch (_) {
      if (!silent) {
        locationError = 'Could not get GPS location. Try again or search manually.';
      }
    } finally {
      isLocating = false;
      notifyListeners();
    }
  }

  Future<void> searchLocations(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      locationSearchResults = [];
      isSearchingLocation = false;
      notifyListeners();
      return;
    }

    final requestId = ++_locationSearchGeneration;
    isSearchingLocation = true;
    locationError = null;
    notifyListeners();

    try {
      final results = await _geocoding.search(trimmed, limit: 5);
      if (requestId != _locationSearchGeneration) return;
      locationSearchResults = results;
      if (locationSearchResults.isEmpty) {
        locationError = 'No places found for "$trimmed".';
      }
    } on GeocodingException catch (e) {
      if (requestId != _locationSearchGeneration) return;
      locationError = e.message;
      locationSearchResults = [];
    } catch (_) {
      if (requestId != _locationSearchGeneration) return;
      locationError = 'Search failed. Check your connection and try again.';
      locationSearchResults = [];
    } finally {
      if (requestId == _locationSearchGeneration) {
        isSearchingLocation = false;
        notifyListeners();
      }
    }
  }

  void selectLocationSearchResult(LocationData location) {
    _confirmLocation(location);
    notifyListeners();
  }

  Future<void> setLocationQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    isSearchingLocation = true;
    locationError = null;
    notifyListeners();

    try {
      final resolved = await _geocoding.forwardGeocode(trimmed);
      if (resolved != null) {
        selectLocationSearchResult(resolved);
      } else {
        locationError = 'No results for "$trimmed". Try a different search.';
        notifyListeners();
      }
    } on GeocodingException catch (e) {
      locationError = e.message;
      notifyListeners();
    } catch (_) {
      locationError = 'Search failed. Check your connection.';
      notifyListeners();
    } finally {
      isSearchingLocation = false;
      notifyListeners();
    }
  }

  // --- Discovery ---

  Future<void> discoverPlaces({bool isRetry = false}) async {
    if (_discoverInFlight != null) {
      return _discoverInFlight!;
    }
    _discoverInFlight = _discoverPlacesImpl(isRetry: isRetry);
    try {
      await _discoverInFlight;
    } finally {
      _discoverInFlight = null;
    }
  }

  Future<void> _discoverPlacesImpl({required bool isRetry}) async {
    if (!_locationConfirmed || selectedLocation == null) {
      discoveryError = 'Set your location (GPS or search) before discovering places.';
      error = discoveryError;
      isLoading = false;
      notifyListeners();
      return;
    }

    isLoading = true;
    selectedResultPlace = null;
    if (!isRetry) {
      error = null;
      discoveryError = null;
      showingOfflineResults = false;
      _discoveryRetryAttempt = 0;
    }
    notifyListeners();

    try {
      final origin = selectedLocation!;
      final mood = selectedMoodType ?? MoodType.chill;
      final companion = _companionFromLabel(selectedCompanion) ?? CompanionType.solo;
      final time = _timeFromLabel(selectedTime) ?? TimeOfDaySlot.afternoon;

      places = await _places.discover(
        origin: origin,
        mood: mood,
        time: time,
        companion: companion,
      );
      await _storage.savePlacesCache(places);
      showingOfflineResults = false;
      discoveryError = null;
      _discoveryRetryAttempt = 0;
      _recomputeFilteredPlaces();
    } on PlacesServiceException catch (e) {
      final cached = await _storage.loadPlacesCache();
      if (cached.isNotEmpty) {
        places = cached;
        _places.seedRegistry(cached);
        showingOfflineResults = true;
        discoveryError = null;
        _recomputeFilteredPlaces();
      } else {
        discoveryError = e.message;
        places = [];
        filteredPlaces = [];
      }
    } catch (_) {
      discoveryError = 'Discovery failed. Check your connection and try again.';
      places = [];
      filteredPlaces = [];
    } finally {
      isLoading = false;
      isDiscoveryRetrying = false;
      notifyListeners();
    }
  }

  Future<void> retryDiscoverPlaces() async {
    if (isDiscoveryRetrying || isLoading) return;
    isDiscoveryRetrying = true;
    _discoveryRetryAttempt++;
    notifyListeners();

    final exponent = (_discoveryRetryAttempt - 1).clamp(0, 4);
    final delayMs = 1000 * (1 << exponent);
    await Future<void>.delayed(Duration(milliseconds: delayMs));
    await discoverPlaces(isRetry: true);
  }

  void setResultsSearch(String query) {
    resultsSearchQuery = query;
    _recomputeFilteredPlaces();
    notifyListeners();
  }

  void selectResultPlace(Place? place) {
    selectedResultPlace = place;
    notifyListeners();
  }

  void clearResultSelection() {
    selectedResultPlace = null;
    notifyListeners();
  }

  void resetResultsFilters() {
    resultsSearchQuery = '';
    selectedResultPlace = null;
    _recomputeFilteredPlaces();
    notifyListeners();
  }

  void _recomputeFilteredPlaces() {
    if (places.isEmpty) {
      filteredPlaces = [];
      return;
    }
    var list = List<Place>.from(places);
    final mood = _moodFromLabel(selectedMood);
    if (mood != null) {
      final matched = list.where((p) => p.moods.contains(mood)).toList();
      list = matched.isEmpty ? list : matched;
    }
    final q = resultsSearchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                p.tag.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q) ||
                (p.address?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    filteredPlaces = list;
  }

  // --- Favorites ---

  void clearResultsSearch() {
    resultsSearchQuery = '';
    _recomputeFilteredPlaces();
    notifyListeners();
  }

  Future<void> toggleFavorite(String placeId) async {
    if (favoriteIds.contains(placeId)) {
      favoriteIds = {...favoriteIds}..remove(placeId);
      favoriteVisitOrder = favoriteVisitOrder.where((id) => id != placeId).toList();
    } else {
      favoriteIds = {...favoriteIds, placeId};
      favoriteVisitOrder = [placeId, ...favoriteVisitOrder.where((id) => id != placeId)];
    }
    await _storage.saveBookmarks(favoriteIds);
    await _storage.saveFavoriteVisitOrder(favoriteVisitOrder);
    notifyListeners();
  }

  Future<void> recordPlaceVisit(String placeId) async {
    if (!favoriteIds.contains(placeId)) return;
    favoriteVisitOrder = [placeId, ...favoriteVisitOrder.where((id) => id != placeId)];
    await _storage.saveFavoriteVisitOrder(favoriteVisitOrder);
    notifyListeners();
  }

  List<Place> get savedPlaces {
    final ordered = <Place>[];
    for (final id in favoriteVisitOrder) {
      if (!favoriteIds.contains(id)) continue;
      final place = _places.byId(id);
      if (place != null) ordered.add(place);
    }
    for (final id in favoriteIds) {
      if (favoriteVisitOrder.contains(id)) continue;
      final place = _places.byId(id);
      if (place != null) ordered.add(place);
    }
    return ordered;
  }

  bool isFavorite(String placeId) => favoriteIds.contains(placeId);

  // --- Safety settings ---

  Future<void> saveSafetySettings({
    List<SOSContact>? contacts,
    String? pin,
    String? name,
  }) async {
    if (contacts != null) emergencyContacts = List<SOSContact>.from(contacts);
    if (pin != null) sosPin = pin;
    if (name != null) userName = name;

    await _storage.saveSettings(
      UserSettings(
        contacts: emergencyContacts,
        safetyPin: sosPin ?? '',
        shareLiveLocation: true,
      ),
    );
    if (name != null) await _storage.saveUserName(name);
    notifyListeners();
  }

  bool validatePin(String pin) {
    final expected = hasSosPin ? sosPin!.trim() : AppConstants.defaultSafetyPin;
    return pin == expected;
  }

  bool get hasSosPin {
    final pin = sosPin?.trim() ?? '';
    return pin.length >= 4 && pin.length <= 6;
  }

  // --- Typed helpers (back-compat for widgets using enums) ---

  MoodType? get selectedMoodType => _moodFromLabel(selectedMood);

  MoodType get mood => selectedMoodType ?? MoodType.chill;

  CompanionType get companion => _companionFromLabel(selectedCompanion) ?? CompanionType.partner;

  TimeOfDaySlot get timeSlot => _timeFromLabel(selectedTime) ?? TimeOfDaySlot.afternoon;

  bool get hasValidLocation => _locationConfirmed && selectedLocation != null;

  bool get canDiscoverPlaces =>
      hasValidLocation && selectedMood != null && selectedMood!.isNotEmpty;

  String get moodChipLabel => selectedMoodType?.chipLabel ?? '';

  LocationData get location => selectedLocation ?? LocationData.unset;

  List<Place> get results => filteredPlaces;

  Set<String> get bookmarkedIds => favoriteIds;

  bool get isLocatingGps => isLocating;

  UserSettings get settings => UserSettings(
        contacts: emergencyContacts,
        safetyPin: sosPin ?? '',
      );

  String get resultsHeadline => MoodMapper.headline(mood);

  String get locationChip =>
      hasValidLocation ? location.shortLabel.toUpperCase() : 'SET LOCATION';

  LatLng get mapCenter => (selectedLocation ?? LocationData.fallback).latLng;

  void setMood(MoodType value) => setSelectedMood(value.label);

  void setCompanion(CompanionType value) => setSelectedCompanion(value.label);

  void setTimeSlot(TimeOfDaySlot value) => setSelectedTime(value.label);

  bool isBookmarked(String id) => isFavorite(id);

  Future<void> toggleBookmark(String id) => toggleFavorite(id);

  Future<void> saveSettings(UserSettings value) => saveSafetySettings(
        contacts: value.contacts,
        pin: value.safetyPin,
      );

  MoodType? _moodFromLabel(String? label) {
    if (label == null) return null;
    for (final m in MoodType.values) {
      if (m.label.toLowerCase() == label.toLowerCase()) return m;
    }
    return null;
  }

  CompanionType? _companionFromLabel(String? label) {
    if (label == null) return null;
    for (final c in CompanionType.values) {
      if (c.label.toLowerCase() == label.toLowerCase()) return c;
    }
    return null;
  }

  TimeOfDaySlot? _timeFromLabel(String? label) {
    if (label == null) return null;
    for (final t in TimeOfDaySlot.values) {
      if (t.label.toLowerCase() == label.toLowerCase()) return t;
    }
    return null;
  }

  @override
  void dispose() {
    _locationSearchDebouncer.dispose();
    sos.dispose();
    super.dispose();
  }
}

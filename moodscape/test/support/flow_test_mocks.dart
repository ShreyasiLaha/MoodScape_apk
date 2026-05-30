import 'package:latlong2/latlong.dart';

import 'package:moodscape/models/location_data.dart';
import 'package:moodscape/models/place.dart';
import 'package:moodscape/services/geocoding_service.dart';
import 'package:moodscape/services/location_service.dart';
import 'package:moodscape/services/places_service.dart';

/// Deterministic places for flow tests (no network).
List<Place> sampleFlowPlaces() => [
      Place(
        id: 'flow-park-1',
        name: 'Misty Ridge Trail',
        tag: 'Park',
        description: 'A hidden forest path for adventurous souls.',
        imageUrl: 'https://example.com/park.jpg',
        rating: 4.6,
        coordinate: const LatLng(45.528, -122.68),
        bestTime: 'Afternoon',
        tip: 'Wear sturdy shoes.',
        moods: [MoodType.adventure, MoodType.peaceful],
        distanceKm: 1.2,
        address: 'Forest Park, Portland, OR',
      ),
    ];

class FakeLocationService extends LocationService {
  @override
  Future<LocationData> getCurrentLocation() async {
    return const LocationData(
      latitude: 45.5231,
      longitude: -122.6765,
      displayName: 'Current Location',
      isGps: true,
    );
  }
}

class FakeGeocodingService extends GeocodingService {
  FakeGeocodingService() : super(client: null);

  @override
  Future<LocationData> reverseGeocode(LatLng point) async {
    return LocationData(
      latitude: point.latitude,
      longitude: point.longitude,
      displayName: 'Portland, Oregon, United States',
      city: 'Portland',
      country: 'United States',
      isGps: true,
    );
  }

  @override
  Future<List<LocationData>> search(String query, {int limit = 5}) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return [];
    if (q.contains('seattle')) {
      return [
        const LocationData(
          latitude: 47.6062,
          longitude: -122.3321,
          displayName: 'Seattle, Washington, United States',
          city: 'Seattle',
          country: 'United States',
        ),
      ];
    }
    return [];
  }

  @override
  Future<LocationData?> forwardGeocode(String query) async {
    final results = await search(query);
    return results.isEmpty ? null : results.first;
  }
}

class FakePlacesService extends PlacesService {
  FakePlacesService(this._results) : super();

  final List<Place> _results;

  @override
  Future<List<Place>> discover({
    required LocationData origin,
    required MoodType mood,
    required TimeOfDaySlot time,
    CompanionType companion = CompanionType.solo,
  }) async {
    seedRegistry(_results);
    return _results;
  }
}

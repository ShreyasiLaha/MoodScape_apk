import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/location_data.dart';
import '../utils/constants.dart';

class GeocodingException implements Exception {
  GeocodingException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GeocodingService {
  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> get _headers => {
        'User-Agent': AppConstants.nominatimUserAgent,
        'Accept': 'application/json',
      };

  /// Reverse: `.../reverse?format=json&lat={lat}&lon={lon}`
  Future<LocationData> reverseGeocode(LatLng point) async {
    final uri = Uri.parse(
      '${AppConstants.nominatimBase}/reverse'
      '?format=json&lat=${point.latitude}&lon=${point.longitude}',
    );
    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw GeocodingException('Could not resolve address for this point.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return _fromReverseJson(data, point.latitude, point.longitude, isGps: true);
  }

  /// Search: `.../search?format=json&q={query}&limit=5`
  Future<List<LocationData>> search(String query, {int limit = 5}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.parse(
      '${AppConstants.nominatimBase}/search'
      '?format=json&q=${Uri.encodeComponent(trimmed)}&limit=$limit',
    );
    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw GeocodingException('Location search is temporarily unavailable.');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(_fromSearchJson)
        .where((loc) => loc.latitude != 0 || loc.longitude != 0)
        .toList();
  }

  /// Single-result forward geocode (used when submitting search without picking a row).
  Future<LocationData?> forwardGeocode(String query) async {
    final results = await search(query, limit: 1);
    return results.isEmpty ? null : results.first;
  }

  LocationData _fromReverseJson(
    Map<String, dynamic> data,
    double lat,
    double lon, {
    bool isGps = false,
  }) {
    final address = data['address'] as Map<String, dynamic>? ?? {};
    final city = _firstNonEmpty([
      address['city'],
      address['town'],
      address['village'],
      address['municipality'],
      address['county'],
    ]);
    final country = address['country']?.toString();
    final display = data['display_name'] as String? ?? 'Current Location';

    return LocationData(
      latitude: lat,
      longitude: lon,
      displayName: display,
      city: city,
      country: country,
      isGps: isGps,
    );
  }

  LocationData _fromSearchJson(Map<String, dynamic> item) {
    final lat = double.tryParse(item['lat']?.toString() ?? '') ?? 0;
    final lon = double.tryParse(item['lon']?.toString() ?? '') ?? 0;
    final display = item['display_name'] as String? ?? 'Unknown place';
    final address = item['address'] as Map<String, dynamic>?;
    final city = address != null
        ? _firstNonEmpty([
            address['city'],
            address['town'],
            address['village'],
          ])
        : display.split(',').first.trim();

    return LocationData(
      latitude: lat,
      longitude: lon,
      displayName: display,
      city: city,
      country: address?['country']?.toString(),
    );
  }

  String? _firstNonEmpty(List<dynamic> values) {
    for (final v in values) {
      final s = v?.toString().trim();
      if (s != null && s.isNotEmpty) return s;
    }
    return null;
  }

}

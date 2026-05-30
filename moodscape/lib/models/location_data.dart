import 'package:latlong2/latlong.dart';

class LocationData {
  const LocationData({
    required this.latitude,
    required this.longitude,
    this.displayName = 'Current Location',
    this.city,
    this.country,
    this.isGps = false,
  });

  final double latitude;
  final double longitude;
  final String displayName;
  final String? city;
  final String? country;
  final bool isGps;

  LatLng get latLng => LatLng(latitude, longitude);

  String get shortLabel {
    if (city != null && city!.isNotEmpty) return city!;
    return displayName.split(',').first.trim();
  }

  LocationData copyWith({
    double? latitude,
    double? longitude,
    String? displayName,
    String? city,
    String? country,
    bool? isGps,
  }) {
    return LocationData(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      displayName: displayName ?? this.displayName,
      city: city ?? this.city,
      country: country ?? this.country,
      isGps: isGps ?? this.isGps,
    );
  }

  /// Map preview only — not valid for discovery until user confirms GPS/search.
  static const fallback = LocationData(
    latitude: 45.5231,
    longitude: -122.6765,
    displayName: 'Portland, OR',
    city: 'Portland',
    country: 'United States',
  );

  static const unset = LocationData(
    latitude: 0,
    longitude: 0,
    displayName: 'Set your location',
  );
}

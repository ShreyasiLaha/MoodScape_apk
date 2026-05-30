import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/location_data.dart';

class LocationPermissionDenied implements Exception {
  LocationPermissionDenied(this.message);
  final String message;
}

class LocationServicesDisabled implements Exception {
  LocationServicesDisabled(this.message);
  final String message;
}

class LocationGpsUnavailable implements Exception {
  LocationGpsUnavailable(this.message);
  final String message;
}

class LocationService {
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() => Geolocator.requestPermission();

  Future<LocationData> getCurrentLocation() async {
    final enabled = await isServiceEnabled();
    if (!enabled) {
      throw LocationServicesDisabled(
        'Location services are turned off. Enable GPS or search for a place manually.',
      );
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationPermissionDenied(
        'Location permission denied. Allow access in Settings or search manually.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationPermissionDenied(
        'Location permission permanently denied. Open Settings to allow access.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        displayName: 'Current Location',
        isGps: true,
      );
    } on TimeoutException {
      throw LocationGpsUnavailable(
        'GPS signal not available. Move outdoors or search for a city manually.',
      );
    } on LocationServiceDisabledException {
      throw LocationServicesDisabled(
        'Location services are turned off. Enable GPS or search manually.',
      );
    }
  }
}

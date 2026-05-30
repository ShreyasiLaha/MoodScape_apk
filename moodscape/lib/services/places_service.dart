import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/location_data.dart';
import '../models/place.dart';
import '../utils/constants.dart';
import '../utils/mood_mapper.dart';

class PlacesServiceException implements Exception {
  PlacesServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Discovers nearby places via the Overpass API (OpenStreetMap).
class PlacesService {
  PlacesService({http.Client? client}) : _client = client ?? http.Client() {
    for (final place in _fallbackCatalog) {
      _registry[place.id] = place;
    }
  }

  final http.Client _client;
  final Distance _distance = const Distance();

  List<Place> _lastResults = [];

  /// OSM tag filters per mood resonance (Step 9).
  static const Map<String, List<String>> moodTags = {
    'Peaceful': [
      'amenity=library',
      'amenity=place_of_worship',
      'leisure=park',
      'leisure=garden',
    ],
    'Romantic': [
      'amenity=cafe',
      'amenity=restaurant',
      'tourism=viewpoint',
    ],
    'Chill': [
      'amenity=cafe',
      'amenity=pub',
      'amenity=bar',
    ],
    'Adventure': [
      'leisure=nature_reserve',
      'tourism=viewpoint',
      'leisure=park',
      'waterway=waterfall',
    ],
    'Fun': [
      'amenity=restaurant',
      'amenity=bar',
      'amenity=nightclub',
    ],
    'Study/Work': [
      'amenity=library',
      'amenity=cafe',
      'amenity=university',
    ],
  };

  static final List<Place> _fallbackCatalog = [
    Place(
      id: 'grove',
      name: 'The Hushed Grove',
      tag: 'Secret Grove',
      description:
          'An ancient assembly of oaks hidden within the city\'s western edge, perfect for quiet reflection.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCQm3Re6rPE7t5fDKtakrYeez2EnOm6JniKkvY3jO--FEYC-CPRB_3oIywpUz3Ir4DQTwNX3lZmdxM84PnddhPzeaU0d7cCJ7NPxyu9NiVSlYfRRUcE5gXipNC45koa-dOmn36BaYksgh3aoZXBdilSQgWBLbnsJ0dgrvTrsjz9rzPIIAfC3tfgilb9-QvTSLP5_BtkqnMLPhMxI3iU39DnKeVO0mD91yQxEh_M58z05FkiXswFosZTw72oR3OmV17VqRncaUHgrVUZ',
      rating: 4.8,
      coordinate: LatLng(45.5231, -122.6765),
      bestTime: 'Evening',
      tip: 'Wear boots',
      moods: [MoodType.peaceful, MoodType.chill],
    ),
    Place(
      id: 'inlet',
      name: 'Mirror Inlet',
      tag: 'Reflective Water',
      description:
          'A secluded shoreline where the wind rarely reaches, creating a perfect natural mirror.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBUbtcOPcDSuj7qx-y1Xa80PPuzR2pNz5js2HBiNmwb4MMGfmAxjPMUdQ-eO1Gzpw0VACBRr1cwv2M3Pt4DscFedjmZC8R4m0PUF7eeaqLHeesdeG-PtVrAv6iuq_gAKbjF5FZH24vvZF_dFte6TNA--liBF3aYl0h3ByVc1drNMlFVuFCYDiSq1TSyqTjSvj07fQ7GQT1NeahQ_XuCFPfkcKFs3CCv8F2JgJrHVlaW3P67pa9t4r-N7JuluJsq5UcDhz87rRqWgJbO',
      rating: 4.9,
      coordinate: LatLng(45.528, -122.69),
      bestTime: 'Morning',
      tip: 'Bring a journal',
      moods: [MoodType.peaceful, MoodType.romantic],
    ),
    Place(
      id: 'solarium',
      name: 'The Stone Solarium',
      tag: 'Urban Retreat',
      description:
          'A brutalist masterpiece reclaimed by vines, offering the ultimate urban escape for reading.',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDukp56JWJgVWykxmDAT25yMfXAeYAa2QwbdoPQNUHX6FhQLFcWuZdJ1620rEm1vl8fihcuAvV1YsB-aSU5Mnr4nyjvgzEZYnp6X7OvhEQrqWAwts_mZP-VHkIoubMH1Gyt7zKOmI1Po86IpdLpk5P9qbbc2C3mzC7-Bky4wu_LwvjJoDR5L3yMAcBmYHDNJb7PLGX5Y07_7IbgohuYBP7J4wQAlk_m8hQ6Gn6Ym_6fWzMjIlU4Jed-MtKCydis-BeoS-CPkb01Mv5-',
      rating: 4.7,
      coordinate: LatLng(45.52, -122.67),
      bestTime: 'Afternoon',
      tip: 'Quiet hours only',
      moods: [MoodType.studyWork, MoodType.adventure],
    ),
    Place(
      id: 'mist-path',
      name: 'Mistwalker Path',
      tag: 'Forest Trail',
      description:
          'A narrow trail through morning fog where light filters in golden pillars through ancient pines.',
      imageUrl: AppConstants.heroForest,
      rating: 4.6,
      coordinate: LatLng(45.53, -122.68),
      bestTime: 'Morning',
      tip: 'Arrive early',
      moods: [MoodType.peaceful, MoodType.adventure, MoodType.chill],
    ),
    Place(
      id: 'gathering',
      name: 'Lantern Clearing',
      tag: 'Social Grove',
      description:
          'A hidden clearing known to locals for intimate gatherings and warm evening conversations.',
      imageUrl: AppConstants.heroForest,
      rating: 4.5,
      coordinate: LatLng(45.525, -122.71),
      bestTime: 'Evening',
      tip: 'Respect neighbors',
      moods: [MoodType.fun, MoodType.romantic],
    ),
  ];

  static String moodKeyFor(MoodType mood) => switch (mood) {
        MoodType.peaceful => 'Peaceful',
        MoodType.romantic => 'Romantic',
        MoodType.chill => 'Chill',
        MoodType.adventure => 'Adventure',
        MoodType.fun => 'Fun',
        MoodType.studyWork => 'Study/Work',
      };

  /// Builds an Overpass QL query for nodes, ways, and relations around a point.
  @visibleForTesting
  static String buildOverpassQuery({
    required double lat,
    required double lon,
    required int radiusMeters,
    required List<String> tags,
  }) {
    if (tags.isEmpty) {
      throw ArgumentError('At least one OSM tag filter is required.');
    }

    final around = 'around:$radiusMeters,$lat,$lon';
    final clauses = <String>[];

    for (final tag in tags) {
      final parts = tag.split('=');
      if (parts.length != 2) continue;
      final key = parts[0].trim();
      final value = parts[1].trim();
      for (final kind in ['node', 'way', 'relation']) {
        clauses.add('  $kind["$key"="$value"]($around);');
      }
    }

    return '''
[out:json][timeout:25];
(
${clauses.join('\n')}
);
out center tags;
''';
  }

  Future<List<Place>> discover({
    required LocationData origin,
    required MoodType mood,
    required TimeOfDaySlot time,
    CompanionType companion = CompanionType.solo,
  }) async {
    final key = moodKeyFor(mood);
    final tags = moodTags[key] ?? [];

    List<Place> results = [];
    try {
      results = await _fetchFromOverpass(
        origin: origin,
        mood: mood,
        tags: tags,
        radiusMeters: AppConstants.overpassRadiusMeters,
      );

      if (results.length < 3) {
        final expanded = await _fetchFromOverpass(
          origin: origin,
          mood: mood,
          tags: tags,
          radiusMeters: AppConstants.overpassExpandedRadiusMeters,
        );
        if (expanded.length > results.length) {
          results = expanded;
        }
      }
    } catch (e) {
      throw e is PlacesServiceException
          ? e
          : PlacesServiceException('Could not reach the discovery service. Check your connection.');
    }

    if (results.isEmpty) {
      results = _discoverFallback(
        origin: origin,
        mood: mood,
        time: time,
        companion: companion,
      );
    } else {
      results = _rankAndTrim(
        places: results,
        origin: origin,
        mood: mood,
        time: time,
        companion: companion,
      );
    }

    _indexResults(results);
    return results;
  }

  final Map<String, Place> _registry = {};

  void _indexResults(List<Place> results) {
    _lastResults = results;
    for (final place in results) {
      _registry[place.id] = place;
    }
    for (final place in _fallbackCatalog) {
      _registry.putIfAbsent(place.id, () => place);
    }
  }

  void seedRegistry(Iterable<Place> places) {
    for (final place in places) {
      _registry[place.id] = place;
    }
  }

  Place? byId(String id) {
    if (_registry.containsKey(id)) return _registry[id];
    try {
      return _lastResults.firstWhere((p) => p.id == id);
    } catch (_) {
      try {
        return _fallbackCatalog.firstWhere((p) => p.id == id);
      } catch (_) {
        return null;
      }
    }
  }

  Future<List<Place>> _fetchFromOverpass({
    required LocationData origin,
    required MoodType mood,
    required List<String> tags,
    required int radiusMeters,
  }) async {
    final query = buildOverpassQuery(
      lat: origin.latitude,
      lon: origin.longitude,
      radiusMeters: radiusMeters,
      tags: tags,
    );

    final response = await _client
        .post(
          Uri.parse(AppConstants.overpassUrl),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'User-Agent': AppConstants.nominatimUserAgent,
          },
          body: {'data': query},
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw PlacesServiceException('Overpass API returned ${response.statusCode}.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body.containsKey('remark') && (body['elements'] as List?)?.isEmpty != false) {
      final remark = body['remark'] as String?;
      if (remark != null && remark.toLowerCase().contains('error')) {
        throw PlacesServiceException(remark);
      }
    }

    final elements = body['elements'] as List<dynamic>? ?? [];
    return _parseOverpassElements(
      elements: elements,
      origin: origin,
      mood: mood,
    );
  }

  List<Place> _parseOverpassElements({
    required List<dynamic> elements,
    required LocationData origin,
    required MoodType mood,
  }) {
    final seen = <String>{};
    final places = <Place>[];

    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final coordinate = _coordinateFromElement(raw);
      if (coordinate == null) continue;

      final tags = (raw['tags'] as Map<String, dynamic>?) ?? {};
      if (tags.isEmpty) continue;

      final type = raw['type'] as String? ?? 'node';
      final id = raw['id'];
      if (id == null) continue;

      final placeId = 'osm-$type-$id';
      if (!seen.add(placeId)) continue;

      final km = _distance.as(LengthUnit.Kilometer, origin.latLng, coordinate);
      final name = _nameFromTags(tags);
      if (name.isEmpty) continue;

      final category = _categoryLabel(tags);
      final rating = _safetyRating(tags: tags, distanceKm: km);
      final description = _descriptionFor(mood: mood, name: name, tags: tags, category: category);
      final tip = _tipFor(mood: mood, tags: tags, distanceKm: km);
      final bestTime = _bestTimeFor(tags);
      final address = _addressFromTags(tags);
      final tips = _tipsList(primary: tip, tags: tags, rating: rating);

      places.add(
        Place(
          id: placeId,
          name: name,
          tag: category,
          description: description,
          imageUrl: AppConstants.heroForest,
          rating: rating,
          coordinate: coordinate,
          bestTime: bestTime,
          tip: tip,
          moods: [mood],
          distanceKm: km,
          address: address,
          tips: tips,
        ),
      );
    }

    places.sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
    return places;
  }

  LatLng? _coordinateFromElement(Map<String, dynamic> element) {
    final type = element['type'] as String?;
    if (type == 'node') {
      final lat = (element['lat'] as num?)?.toDouble();
      final lon = (element['lon'] as num?)?.toDouble();
      if (lat != null && lon != null) return LatLng(lat, lon);
      return null;
    }

    final center = element['center'] as Map<String, dynamic>?;
    if (center != null) {
      final lat = (center['lat'] as num?)?.toDouble();
      final lon = (center['lon'] as num?)?.toDouble();
      if (lat != null && lon != null) return LatLng(lat, lon);
    }

    final lat = (element['lat'] as num?)?.toDouble();
    final lon = (element['lon'] as num?)?.toDouble();
    if (lat != null && lon != null) return LatLng(lat, lon);

    return null;
  }

  String _nameFromTags(Map<String, dynamic> tags) {
    for (final key in ['name', 'brand', 'operator', 'alt_name']) {
      final v = tags[key]?.toString().trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return '';
  }

  String _categoryLabel(Map<String, dynamic> tags) {
    for (final key in ['amenity', 'leisure', 'tourism', 'waterway', 'shop', 'natural']) {
      final v = tags[key]?.toString();
      if (v != null && v.isNotEmpty) {
        return v.split('_').map(_titleWord).join(' ');
      }
    }
    return 'Hidden Spot';
  }

  static String _titleWord(String w) {
    if (w.isEmpty) return w;
    return '${w[0].toUpperCase()}${w.substring(1)}';
  }

  /// Safety rating between 3.5 and 5.0 from place type and distance.
  double _safetyRating({
    required Map<String, dynamic> tags,
    required double distanceKm,
  }) {
    var base = 4.2;
    final amenity = tags['amenity']?.toString() ?? '';
    final leisure = tags['leisure']?.toString() ?? '';
    final tourism = tags['tourism']?.toString() ?? '';

    base = switch (amenity) {
      'library' || 'place_of_worship' || 'university' => 4.85,
      'cafe' || 'restaurant' => 4.4,
      'bar' || 'pub' || 'nightclub' => 3.75,
      _ => base,
    };

    if (leisure == 'park' || leisure == 'garden' || leisure == 'nature_reserve') {
      base = math.max(base, 4.55);
    }
    if (tourism == 'viewpoint' || tags['waterway'] == 'waterfall') {
      base = math.max(base, 4.35);
    }

    if (distanceKm <= 0.5) {
      base += 0.15;
    } else if (distanceKm <= 1.0) {
      base += 0.08;
    } else if (distanceKm > 3.5) {
      base -= 0.1;
    }

    return base.clamp(3.5, 5.0);
  }

  String _descriptionFor({
    required MoodType mood,
    required String name,
    required Map<String, dynamic> tags,
    required String category,
  }) {
    final moodPhrase = switch (mood) {
      MoodType.peaceful => 'a calm escape suited for slowing down and breathing deep',
      MoodType.romantic => 'an intimate setting for unhurried conversation and soft light',
      MoodType.chill => 'a relaxed corner of the city made for easy hangs',
      MoodType.adventure => 'a spot that rewards curiosity and a little wandering',
      MoodType.fun => 'a lively place where the energy picks up after dark',
      MoodType.studyWork => 'a focused nook with the quiet you need to get things done',
    };

    final detail = tags['description']?.toString();
    if (detail != null && detail.length > 20) {
      return detail.length > 180 ? '${detail.substring(0, 177)}...' : detail;
    }

    final addr = tags['addr:street']?.toString();
    final locationHint = addr != null ? ' on $addr' : ' nearby';

    return '$name is a $category$locationHint — $moodPhrase.';
  }

  String _tipFor({
    required MoodType mood,
    required Map<String, dynamic> tags,
    required double distanceKm,
  }) {
    final amenity = tags['amenity']?.toString() ?? '';
    final leisure = tags['leisure']?.toString() ?? '';

    if (distanceKm > 2.5) return 'Allow extra travel time — it\'s a bit farther out.';
    if (amenity == 'library' || amenity == 'university') return 'Bring headphones; respect quiet zones.';
    if (amenity == 'cafe') return 'Go off-peak for the calmest tables.';
    if (amenity == 'bar' || amenity == 'nightclub') return 'Share your plans with a friend if you stay late.';
    if (leisure == 'park' || leisure == 'nature_reserve') {
      return switch (mood) {
        MoodType.adventure => 'Wear sturdy shoes and check trail conditions.',
        _ => 'Pack water and check sunset times.',
      };
    }
    if (tags['tourism'] == 'viewpoint') return 'Arrive before golden hour for the best views.';
    if (tags['waterway'] == 'waterfall') return 'Trail can be slick — stay on marked paths.';

    return switch (mood) {
      MoodType.peaceful => 'Visit early for the quietest atmosphere.',
      MoodType.romantic => 'Reserve ahead if the venue takes bookings.',
      MoodType.chill => 'Leave your phone on silent and linger awhile.',
      MoodType.adventure => 'Tell someone where you\'re headed.',
      MoodType.fun => 'Check hours — weekends get busy.',
      MoodType.studyWork => 'Grab a corner seat and set a focus timer.',
    };
  }

  String? _addressFromTags(Map<String, dynamic> tags) {
    final parts = <String>[
      if (tags['addr:housenumber'] != null) tags['addr:housenumber'].toString(),
      if (tags['addr:street'] != null) tags['addr:street'].toString(),
      if (tags['addr:city'] != null)
        tags['addr:city'].toString()
      else if (tags['addr:town'] != null)
        tags['addr:town'].toString(),
    ].where((s) => s.trim().isNotEmpty).toList();
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  List<String> _tipsList({
    required String primary,
    required Map<String, dynamic> tags,
    required double rating,
  }) {
    final list = <String>[primary];
    if (tags['opening_hours'] != null) {
      list.add('Check opening hours before you head out.');
    }
    if (rating >= 4.5) {
      list.add('Highly rated spot in this area.');
    }
    list.add('Share your plans with someone if visiting alone.');
    return list.toSet().toList();
  }

  String _bestTimeFor(Map<String, dynamic> tags) {
    final hours = tags['opening_hours']?.toString().toLowerCase() ?? '';
    if (hours.contains('24/7')) return 'Anytime';
    final amenity = tags['amenity']?.toString() ?? '';
    if (amenity == 'bar' || amenity == 'nightclub' || amenity == 'pub') return 'Evening';
    if (amenity == 'cafe' || amenity == 'library') return 'Morning';
    if (tags['leisure'] == 'park') return 'Afternoon';
    return 'Afternoon';
  }

  List<Place> _discoverFallback({
    required LocationData origin,
    required MoodType mood,
    required TimeOfDaySlot time,
    required CompanionType companion,
  }) {
    final withDistance = _fallbackCatalog.map((place) {
      final km = _distance.as(LengthUnit.Kilometer, origin.latLng, place.coordinate);
      return place.copyWith(distanceKm: km);
    }).toList();

    return _rankAndTrim(
      places: withDistance,
      origin: origin,
      mood: mood,
      time: time,
      companion: companion,
    );
  }

  List<Place> _rankAndTrim({
    required List<Place> places,
    required LocationData origin,
    required MoodType mood,
    required TimeOfDaySlot time,
    required CompanionType companion,
  }) {
    final scored = places.map((place) {
      var score = MoodMapper.moodWeight(place, mood);
      if (MoodMapper.matchesBestTime(place.bestTime, time)) {
        score += 0.2;
      }
      final socialMoods = {MoodType.fun, MoodType.romantic};
      if ((companion == CompanionType.friends || companion == CompanionType.family) &&
          place.moods.any(socialMoods.contains)) {
        score += 0.15;
      }
      if (companion == CompanionType.colleagues && place.moods.contains(MoodType.studyWork)) {
        score += 0.1;
      }
      final km = place.distanceKm ??
          _distance.as(LengthUnit.Kilometer, origin.latLng, place.coordinate);
      return (place.copyWith(distanceKm: km), score);
    }).toList();

    scored.sort((a, b) {
      final moodCompare = b.$2.compareTo(a.$2);
      if (moodCompare != 0) return moodCompare;
      return (a.$1.distanceKm ?? 0).compareTo(b.$1.distanceKm ?? 0);
    });

    final filtered =
        scored.where((e) => e.$1.moods.contains(mood) || e.$2 >= 0.3).map((e) => e.$1);
    final list = filtered.isEmpty ? scored.map((e) => e.$1) : filtered;
    return list.take(12).toList();
  }

  void dispose() => _client.close();
}

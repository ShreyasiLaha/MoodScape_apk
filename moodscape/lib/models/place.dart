import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

enum MoodType {
  peaceful('Peaceful & Stress Relief', 'SERENE • CALM', '🕊️'),
  romantic('Romantic', 'WARM • INTIMATE', '❤️'),
  chill('Chill', 'EASY • SLOW', '😎'),
  adventure('Adventure', 'BOLD • WILD', '🏔️'),
  fun('Fun', 'PLAYFUL • BRIGHT', '🎉'),
  studyWork('Study/Work', 'FOCUS • QUIET', '📚');

  const MoodType(this.label, this.subtitle, this.emoji);

  final String label;
  final String subtitle;
  final String emoji;

  /// Short label for summary chips.
  String get chipLabel {
    if (this == MoodType.peaceful) return 'PEACEFUL';
    if (this == MoodType.studyWork) return 'STUDY';
    return label.split(' ').first.toUpperCase();
  }
}

enum CompanionType {
  solo('Solo', 'SOLO', Icons.person_outlined),
  partner('Partner', 'PARTNER', Icons.favorite),
  friends('Friends', 'FRIENDS', Icons.group_outlined),
  family('Family', 'FAMILY', Icons.family_restroom_outlined),
  colleagues('Colleagues', 'COLLEAGUES', Icons.work_outline);

  const CompanionType(this.label, this.chipLabel, this.icon);

  final String label;
  final String chipLabel;
  final IconData icon;
}

enum TimeOfDaySlot {
  morning('Morning', '6AM – 12PM', Icons.wb_twilight),
  afternoon('Afternoon', '12PM – 5PM', Icons.wb_sunny_outlined),
  evening('Evening', '5PM – 9PM', Icons.nights_stay_outlined),
  lateNight('Late Night', '9PM – 6AM', Icons.bedtime_outlined);

  const TimeOfDaySlot(this.label, this.timeRange, this.icon);

  final String label;
  final String timeRange;
  final IconData icon;

  String get chipLabel => label.toUpperCase();
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.tag,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.coordinate,
    required this.bestTime,
    required this.tip,
    required this.moods,
    this.distanceKm,
    this.address,
    this.tips = const [],
  });

  final String id;
  final String name;
  final String tag;
  final String description;
  final String imageUrl;
  final double rating;
  final LatLng coordinate;
  final String bestTime;
  final String tip;
  final List<MoodType> moods;
  final double? distanceKm;
  final String? address;
  final List<String> tips;

  List<String> get allTips {
    if (tips.isNotEmpty) return tips;
    return tip.isNotEmpty ? [tip] : const [];
  }

  String get distanceLabel =>
      distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km away' : 'Nearby';

  Place copyWith({
    double? distanceKm,
    String? address,
    List<String>? tips,
  }) =>
      Place(
        id: id,
        name: name,
        tag: tag,
        description: description,
        imageUrl: imageUrl,
        rating: rating,
        coordinate: coordinate,
        bestTime: bestTime,
        tip: tip,
        moods: moods,
        distanceKm: distanceKm ?? this.distanceKm,
        address: address ?? this.address,
        tips: tips ?? this.tips,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tag': tag,
        'description': description,
        'imageUrl': imageUrl,
        'rating': rating,
        'lat': coordinate.latitude,
        'lon': coordinate.longitude,
        'bestTime': bestTime,
        'tip': tip,
        'moods': moods.map((m) => m.name).toList(),
        'distanceKm': distanceKm,
        'address': address,
        'tips': tips,
      };

  factory Place.fromJson(Map<String, dynamic> json) {
    final moods = <MoodType>[];
    for (final raw in json['moods'] as List<dynamic>? ?? []) {
      final name = raw.toString();
      for (final m in MoodType.values) {
        if (m.name == name) {
          moods.add(m);
          break;
        }
      }
    }

    return Place(
      id: json['id'] as String,
      name: json['name'] as String,
      tag: json['tag'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      coordinate: LatLng(
        (json['lat'] as num).toDouble(),
        (json['lon'] as num).toDouble(),
      ),
      bestTime: json['bestTime'] as String? ?? 'Afternoon',
      tip: json['tip'] as String? ?? '',
      moods: moods.isEmpty ? [MoodType.chill] : moods,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      address: json['address'] as String?,
      tips: (json['tips'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}

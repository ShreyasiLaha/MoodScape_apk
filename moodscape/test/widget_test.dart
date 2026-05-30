import 'package:flutter_test/flutter_test.dart';
import 'package:moodscape/app/responsive.dart';
import 'package:moodscape/app/theme.dart';
import 'package:moodscape/models/location_data.dart';
import 'package:moodscape/models/place.dart';
import 'package:moodscape/services/places_service.dart';
import 'package:moodscape/utils/mood_mapper.dart';

void main() {
  group('Overpass query builder', () {
    test('includes nodes, ways, relations and radius', () {
      final query = PlacesService.buildOverpassQuery(
        lat: 45.5231,
        lon: -122.6765,
        radiusMeters: 2000,
        tags: ['amenity=library', 'leisure=park'],
      );

      expect(query, contains('around:2000,45.5231,-122.6765'));
      expect(query, contains('node["amenity"="library"]'));
      expect(query, contains('way["amenity"="library"]'));
      expect(query, contains('relation["amenity"="library"]'));
      expect(query, contains('leisure"="park"'));
      expect(query, contains('out center tags'));
    });

    test('moodTags map matches Step 9 spec', () {
      expect(PlacesService.moodTags['Peaceful'], contains('amenity=library'));
      expect(PlacesService.moodTags['Study/Work'], contains('amenity=university'));
      expect(PlacesService.moodTags['Adventure'], contains('waterway=waterfall'));
    });
  });

  group('mood mapper', () {
    test('headlines', () {
      expect(MoodMapper.headline(MoodType.adventure), contains('Adventure'));
    });

    test('time slot matches place best time', () {
      expect(MoodMapper.matchesBestTime('Morning', TimeOfDaySlot.morning), isTrue);
      expect(MoodMapper.matchesBestTime('Evening', TimeOfDaySlot.evening), isTrue);
    });
  });

  test('discover falls back to catalog when Overpass unavailable', () async {
    final service = PlacesService();
    final results = await service.discover(
      origin: LocationData.fallback,
      mood: MoodType.peaceful,
      time: TimeOfDaySlot.morning,
    );
    expect(results, isNotEmpty);
    expect(results.first.distanceKm, isNotNull);
    expect(results.first.rating, inInclusiveRange(3.5, 5.0));
  });

  test('responsive breakpoints match Step 17 spec', () {
    expect(ResponsiveData(599).layout, ScreenLayout.mobile);
    expect(ResponsiveData(600).layout, ScreenLayout.tablet);
    expect(ResponsiveData(1199).layout, ScreenLayout.tablet);
    expect(ResponsiveData(1200).layout, ScreenLayout.desktop);

    expect(ResponsiveData(400).useBottomSheet, isTrue);
    expect(ResponsiveData(400).useSidePanel, isFalse);
    expect(ResponsiveData(800).useSidePanel, isTrue);
    expect(ResponsiveData(800).placeGridColumns, 2);
    expect(ResponsiveData(1400).useSplitView, isTrue);
    expect(ResponsiveData(1400).placeGridColumns, 3);
    expect(ResponsiveData(1400).showBottomNav, isFalse);
  });

  test('Stitch animation tokens are defined', () {
    expect(AppAnimations.pageTransition.inMilliseconds, 700);
    expect(AppAnimations.heartBounce.inMilliseconds, 300);
    expect(AppAnimations.sosPulseRing.inSeconds, 2);
    expect(AppAnimations.cardScaleSelected, 1.05);
  });

  test('mood key mapping', () {
    expect(PlacesService.moodKeyFor(MoodType.studyWork), 'Study/Work');
    expect(PlacesService.moodKeyFor(MoodType.peaceful), 'Peaceful');
  });
}

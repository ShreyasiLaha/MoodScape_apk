import '../models/place.dart';

/// Maps mood resonance to discovery metadata (selector + results copy).
abstract final class MoodMapper {
  static String headline(MoodType mood) => switch (mood) {
        MoodType.peaceful => 'Filtered for Serenity',
        MoodType.romantic => 'Filtered for Romance',
        MoodType.chill => 'Filtered for Ease',
        MoodType.adventure => 'Filtered for Adventure',
        MoodType.fun => 'Filtered for Fun',
        MoodType.studyWork => 'Filtered for Focus',
      };

  static List<String> tags(MoodType mood) => switch (mood) {
        MoodType.peaceful => ['serene', 'still', 'water', 'grove'],
        MoodType.romantic => ['intimate', 'warm', 'sunset', 'garden'],
        MoodType.chill => ['easy', 'slow', 'café', 'shore'],
        MoodType.adventure => ['trail', 'bold', 'peak', 'wild'],
        MoodType.fun => ['playful', 'bright', 'gathering', 'music'],
        MoodType.studyWork => ['quiet', 'focus', 'library', 'desk'],
      };

  static String bestTimeLabel(TimeOfDaySlot slot) => slot.label;

  static bool matchesBestTime(String placeBestTime, TimeOfDaySlot slot) {
    final t = placeBestTime.toLowerCase();
    return switch (slot) {
      TimeOfDaySlot.morning => t.contains('morning') || t.contains('dawn'),
      TimeOfDaySlot.afternoon => t.contains('afternoon') || t.contains('noon'),
      TimeOfDaySlot.evening => t.contains('evening') || t.contains('dusk'),
      TimeOfDaySlot.lateNight => t.contains('late') || t.contains('night') || t.contains('midnight'),
    };
  }

  static double moodWeight(Place place, MoodType mood) {
    return place.moods.contains(mood) ? 1.0 : 0.3;
  }

  static String companionSuggestion(CompanionType companion) => switch (companion) {
        CompanionType.solo => 'Ideal for solo exploration and quiet reflection.',
        CompanionType.partner => 'Perfect for an intimate visit together.',
        CompanionType.friends => 'Great for a small group outing.',
        CompanionType.family => 'Family-friendly pacing recommended.',
        CompanionType.colleagues => 'Works well for a casual team break.',
      };
}

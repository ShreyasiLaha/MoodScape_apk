import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/place.dart';
import '../models/sos_contact.dart';
import '../models/user_settings.dart';

class StorageService {
  static const _settingsKey = 'user_settings';
  static const _bookmarksKey = 'bookmarked_places';
  static const _favoriteOrderKey = 'favorite_visit_order';
  static const _placesCacheKey = 'cached_discover_places';
  static const _feedbackKey = 'last_feedback_rating';
  static const _feedbackTextKey = 'last_feedback_text';
  static const _userNameKey = 'user_name';

  Future<UserSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return const UserSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final contacts = (map['contacts'] as List<dynamic>?)
              ?.map((e) => SosContact.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const UserSettings().contacts;
      return UserSettings(
        contacts: contacts,
        safetyPin: map['safetyPin'] as String? ?? const UserSettings().safetyPin,
        shareLiveLocation: map['shareLiveLocation'] as bool? ?? true,
      );
    } catch (_) {
      return const UserSettings();
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _settingsKey,
      jsonEncode({
        'safetyPin': settings.safetyPin,
        'shareLiveLocation': settings.shareLiveLocation,
        'contacts': settings.contacts.map((c) => c.toJson()).toList(),
      }),
    );
  }

  Future<Set<String>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_bookmarksKey)?.toSet() ?? {};
  }

  Future<void> saveBookmarks(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarksKey, ids.toList());
  }

  Future<List<String>> loadFavoriteVisitOrder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoriteOrderKey) ?? [];
  }

  Future<void> saveFavoriteVisitOrder(List<String> order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteOrderKey, order);
  }

  Future<void> savePlacesCache(List<Place> places) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _placesCacheKey,
      jsonEncode(places.map((p) => p.toJson()).toList()),
    );
  }

  Future<List<Place>> loadPlacesCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_placesCacheKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Place.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFeedbackRating(int rating) async {
    await saveFeedback(rating: rating);
  }

  Future<void> saveFeedback({
    required int rating,
    String? comment,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_feedbackKey, rating);
    final trimmed = comment?.trim() ?? '';
    if (trimmed.isEmpty) {
      await prefs.remove(_feedbackTextKey);
    } else {
      await prefs.setString(_feedbackTextKey, trimmed);
    }
  }

  Future<String?> loadFeedbackComment() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_feedbackTextKey);
  }

  Future<String> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey) ?? 'Explorer';
  }

  Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }
}

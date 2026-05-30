import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Reads Stitch export files — delegates to [MoodscapeTheme] / [StitchDesignTokens].
class DesignExtractor {
  Future<void> load() => MoodscapeTheme.loadFromStitch();

  bool get hasStitchExport => MoodscapeTheme.isLoadedFromStitch;

  Map<String, Color> loadColors() => MoodscapeTheme.tokens.colors;

  List<String> get imageUrls {
    // URLs are centralized in AppConstants; tokens hold colors/typography.
    return [];
  }
}

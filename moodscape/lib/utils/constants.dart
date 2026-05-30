import 'package:flutter/rendering.dart' show ScrollCacheExtent;

/// App-wide constants including Stitch asset URLs (CDN from HTML export).
abstract final class AppConstants {
  static const String appName = 'MoodScape';
  static const String nominatimBase = 'https://nominatim.openstreetmap.org';
  static const String nominatimUserAgent = 'MoodScape/1.0 (discovery-app)';
  static const String overpassUrl = 'https://overpass-api.de/api/interpreter';
  static const int overpassRadiusMeters = 2000;
  static const int overpassExpandedRadiusMeters = 5000;
  static const String defaultSafetyPin = '8842';
  static const int sosCountdownSeconds = 3;

  // Performance (Step 20)
  static const int resultsSearchDebounceMs = 300;
  static const int locationSearchDebounceMs = 500;
  static const double listCacheExtent = 400;

  static ScrollCacheExtent get listScrollCacheExtent =>
      ScrollCacheExtent.pixels(listCacheExtent);
  static const Duration mapTileMaxStale = Duration(days: 14);
  static const String osmTileUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmTileUserAgent = 'com.moodscape.app';

  /// Relative to Flutter project root (`moodscape/`).
  static const String stitchExportRelative =
      '../stitch_moodscape_explorer_ui/stitch_moodscape_explorer_ui';

  static const String stitchDesignMd = '$stitchExportRelative/verdant_sanctuary/DESIGN.md';

  // Stitch CDN imagery (from code.html exports)
  static const String heroForest =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCdriiFttfEw6KvVv6C_BDj6UFLKthsjDpwaVCE5BvhCH5TZluH4ap5omfvYa6qoKtUnl9GTnA6w5Cm570AqpdFQbQnuePNCEVyUKIAPz5wW5azKO3I_xKqxzrWMx18gVPhm2VxFdskKJ40K79xFP9MmnZmKz4jgkR8KRX8GNwHj_4amFR8KCQGGgBiCNNkTkbEbq4O7ttRcmaDPOr9o_C8KUeGaXm1aWudroY4YZvlG5gJrJySg3-HWljdBmdi4eiaZYcZ3o1oCoNF';

  static const String moodIconsSprite =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcAo1VEMKxRjULfBVXsSlyDMYEAiyNfVPj35ovc6XTKVcK1xyh07siGEA5iHfXZ4V2OfSakuxjT-SR7qzPOTAV59aD5ikLYF-txwvI6Kri5AiQyiQ1kk6N8K1OymAXHSsBsZZqy5QJbzUtXkmmW1cS6T8Ja-X-Hwy3vc_GOgTH-nfqIW3YA3fD3aC2Bb4SHTz8X14_k7qaMAbq3HpsYTCdc58HNN1yN7MEFuEvMQkfLFCpj0AVU_91Bhmb47nArKsbjjXlUxKDuMLW';

  static const String discoveryMap =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAuSNf4r06ENCd5jDVbmqgipqdKw7iINLTP_5unWRY6x_s5b1gcrP7d2YWtVeQjF9epJkZZxHYl7Fjs9INBHs-mnC--3AMaWOcXblgeB1j2Ds_T3Wswo1Xjursk7cib8c0TqekHqP_Y5iBegkc56p13qVY5PxQ9V_rr-JLdAu9O6xl8rGIlV5E32hLHpXfFEbjHYoJsM1GxPNSkQk4bkay7yNAgni3cv3sp-WVDvOMVCppCS2M_9jkAZjlHmE_2muC8GiJl4XoAdzEK';

  static const String settingsBackdrop =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCltscwkVA76KCPRevZwhipT05j6m-CbcLFr788nxi5o-EaTw-lSfvQevaSs4DJv-NZZWki55MQ6wqEsSliHziZzUQyhtgX9J2oJ_JYpq4ExQu6VT9OBhjiouRL1PCpTCT7wCNzSAAB5NZaCwE7SlpfcTd6z7PtsNwR2fBgr6j3mS6iGn6Tw2JesJGY_E_R5Ij1ShyO3tvACzdj16oNJe21E5RAL9nWLs054fwRs21Q7E6lSpV6b-fgIxRIMTFKzVdX420Wtg-8O0sg';

  static const String feedbackBackdrop =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAKCC7gDUpTti3HKN-hEaJlS5KC0TdtXuN1ZYnT5cuzT0ii0kuhawq16o60LQpm1CHTNdxTzGFInGr1091DPIBAMHJeiGO9kxsaKKwX-aLsjLsQ0IXnFNYgUDu7k9MmoqImXy0Q-c6XD-bjJtLdvD9zTnbrsCePpsjVDUyvT8BbpBxnRGGgYZnpzawAvKlJ2BJpg8DHibEUO1vA_jWslYWJpbJsCygh5syGOLIWwWIMzrdJzdFhDIkWUtcoC_1eFxzW8eRJ1Hd62tPc';

  static const String sosMap =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA8tCl2_vnQLSHhpAzkpL-IUlkq67Wf2CQqxDy_hIH51aAIHdQXBS99BiHlTosyB2Z-29YOASU1pYMsSTVheXYwklQaBoAFH-mNAiyot5R5hK0JcIa9gW1KBiFlFYI0AQ2YAHSf1k0IGyjo3kHVjbhx92hDIvPlAFPxChqXxakziBXsTCy1N1sMcNV4e2-kcgsRHJuAFs0wHuVK7kaTM5l2FITnp0KAYLzcsCx4zSRAduLRNhVjfCIBjaSQtt6yqUJAERVcbk46XGOV';

  // Optional bundled assets (drop files into assets/images/)
  static const String assetHero = 'assets/images/hero_forest.jpg';
  static const String assetMoodIcons = 'assets/images/mood_icons.png';

  static const String resultsEmptyIllustration =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAjFaia35AQl5tHegT1JWo1Y6i2UmCFHmkB4Pd15tcod7uwP0J3cwKK846rWABw6VjXZ8ia-fEpdUK6ahVEUa1xqegOZ2pStyz8SEHP67skEDU0Mr-zmE7gWx1Yh33mO7XPRoFmdZvvY2vCH2-8kgJno3xk6oLTZd5tzblxkF0pSfu5WaXXWk3YBOEv5SuFk1Td6N0OB6tBVmmHJmE6pNENCWrQNnE3Vsxeh_05lBslfVgjAkBcfjk2O4TXx40nFSTyYzA3pdNryEsh';
}

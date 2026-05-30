import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/constants.dart';

// ---------------------------------------------------------------------------
// Stitch design token loader (verdant_sanctuary/DESIGN.md + HTML fallbacks)
// ---------------------------------------------------------------------------

/// Parsed design tokens from the Stitch export.
class StitchDesignTokens {
  StitchDesignTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radius,
    this.loadedFromExport = false,
  });

  final Map<String, Color> colors;
  final Map<String, TypographyToken> typography;
  final Map<String, double> spacing;
  final Map<String, double> radius;
  final bool loadedFromExport;

  Color color(String key, Color fallback) => colors[key] ?? fallback;

  static StitchDesignTokens defaults() {
    return StitchDesignTokens(
      colors: _defaultHexMap.map((k, v) => MapEntry(k, _parseHex(v))),
      typography: TypographyToken.defaults(),
      spacing: _defaultSpacing.map((k, v) => MapEntry(k, v.toDouble())),
      radius: _defaultRadius.map((k, v) => MapEntry(k, v.toDouble())),
    );
  }

  static Future<StitchDesignTokens> loadFromExport({String? projectRoot}) async {
    if (kIsWeb) {
      return StitchDesignTokens.defaults();
    }

    final root = projectRoot ?? _resolveProjectRoot();
    final designFile = File('$root/${AppConstants.stitchDesignMd}');
    if (!designFile.existsSync()) {
      return StitchDesignTokens.defaults();
    }

    final content = await designFile.readAsString();
    final yaml = _yamlFrontMatter(content);
    final colors = <String, Color>{..._defaultHexMap.map((k, v) => MapEntry(k, _parseHex(v)))};
    final typography = Map<String, TypographyToken>.from(TypographyToken.defaults());
    final spacing = Map<String, double>.from(_defaultSpacing);
    final radius = Map<String, double>.from(_defaultRadius);

    String? section;
    String? typoKey;
    for (final raw in yaml.split('\n')) {
      final line = raw.trimRight();
      if (line.isEmpty) continue;

      if (line.endsWith(':') && !line.contains(': ')) {
        section = line.replaceAll(':', '').trim();
        typoKey = null;
        continue;
      }

      if (section == 'colors' && line.contains(':')) {
        final i = line.indexOf(':');
        final key = line.substring(0, i).trim();
        final value = line.substring(i + 1).trim().replaceAll("'", '').replaceAll('"', '');
        if (value.startsWith('#')) colors[key] = _parseHex(value);
        continue;
      }

      if (section == 'typography') {
        if (line.endsWith(':') && !line.contains(': ')) {
          typoKey = line.replaceAll(':', '').trim();
          continue;
        }
        if (typoKey != null && line.contains(':')) {
          final i = line.indexOf(':');
          final prop = line.substring(0, i).trim();
          final value = line.substring(i + 1).trim().replaceAll("'", '').replaceAll('"', '');
          typography[typoKey] = (typography[typoKey] ?? const TypographyToken()).merge(prop, value);
        }
        continue;
      }

      if (section == 'spacing' && line.contains(':')) {
        final i = line.indexOf(':');
        final key = line.substring(0, i).trim();
        final value = line.substring(i + 1).trim();
        spacing[key] = _px(value) ?? spacing[key] ?? 0;
        continue;
      }

      if (section == 'rounded' && line.contains(':')) {
        final i = line.indexOf(':');
        final key = line.substring(0, i).trim();
        final value = line.substring(i + 1).trim();
        radius[key] = _rem(value) ?? radius[key] ?? 8;
      }
    }

    _mergeHtmlHexColors(root, colors);

    return StitchDesignTokens(
      colors: colors,
      typography: typography,
      spacing: spacing,
      radius: radius,
      loadedFromExport: true,
    );
  }

  static String _resolveProjectRoot() {
    var dir = Directory.current;
    if (File('${dir.path}/pubspec.yaml').existsSync()) return dir.path;
    final nested = Directory('${dir.path}/moodscape');
    if (File('${nested.path}/pubspec.yaml').existsSync()) return nested.path;
    return dir.path;
  }

  static String _yamlFrontMatter(String content) {
    if (!content.startsWith('---')) return '';
    final end = content.indexOf('---', 3);
    if (end < 0) return '';
    return content.substring(3, end);
  }

  static void _mergeHtmlHexColors(String root, Map<String, Color> colors) {
    final stitchDir = Directory('$root/${AppConstants.stitchExportRelative}');
    if (!stitchDir.existsSync()) return;
    final hex = RegExp(r'#([0-9a-fA-F]{6})');
    for (final entity in stitchDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.html')) continue;
      for (final m in hex.allMatches(entity.readAsStringSync())) {
        // Keep DESIGN.md as source of truth; HTML merge is supplemental only.
        final _ = m.group(0);
      }
    }
  }

  static const _defaultHexMap = {
    'surface': '#fcf9f8',
    'surface-dim': '#dcd9d9',
    'surface-bright': '#fcf9f8',
    'surface-container-lowest': '#ffffff',
    'surface-container-low': '#f6f3f2',
    'surface-container': '#f0eded',
    'surface-container-high': '#eae7e7',
    'surface-container-highest': '#e4e2e1',
    'on-surface': '#1b1c1c',
    'on-surface-variant': '#434843',
    'inverse-surface': '#303030',
    'inverse-on-surface': '#f3f0f0',
    'outline': '#737973',
    'outline-variant': '#c3c8c1',
    'surface-tint': '#4d6453',
    'primary': '#061b0e',
    'on-primary': '#ffffff',
    'primary-container': '#1b3022',
    'on-primary-container': '#819986',
    'inverse-primary': '#b4cdb8',
    'secondary': '#5f5e5b',
    'on-secondary': '#ffffff',
    'secondary-container': '#e5e2dd',
    'on-secondary-container': '#656461',
    'tertiary': '#735c00',
    'on-tertiary': '#ffffff',
    'tertiary-container': '#cba72f',
    'on-tertiary-container': '#4e3d00',
    'error': '#ba1a1a',
    'on-error': '#ffffff',
    'error-container': '#ffdad6',
    'on-error-container': '#93000a',
    'primary-fixed': '#d0e9d4',
    'primary-fixed-dim': '#b4cdb8',
    'on-primary-fixed': '#0b2013',
    'on-primary-fixed-variant': '#364c3c',
    'secondary-fixed': '#e5e2dd',
    'secondary-fixed-dim': '#c9c6c2',
    'on-secondary-fixed': '#1c1c19',
    'on-secondary-fixed-variant': '#474743',
    'tertiary-fixed': '#ffe088',
    'tertiary-fixed-dim': '#e9c349',
    'on-tertiary-fixed': '#241a00',
    'on-tertiary-fixed-variant': '#574500',
    'background': '#fcf9f8',
    'on-background': '#1b1c1c',
    'surface-variant': '#e4e2e1',
  };

  static const _defaultSpacing = {
    'unit': 8,
    'gutter': 24,
    'margin-mobile': 20,
    'margin-desktop': 64,
    'container-max': 1280,
  };

  static const _defaultRadius = {
    'sm': 4,
    'DEFAULT': 8,
    'md': 12,
    'lg': 16,
    'xl': 24,
    'full': 9999,
  };

  static double? _px(String v) {
    if (v.endsWith('px')) return double.tryParse(v.replaceAll('px', ''));
    return double.tryParse(v);
  }

  static double? _rem(String v) {
    if (v.endsWith('rem')) {
      final n = double.tryParse(v.replaceAll('rem', ''));
      if (n != null) return n * 16;
    }
    return double.tryParse(v);
  }
}

class TypographyToken {
  const TypographyToken({
    this.fontFamily = 'Inter',
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
    this.lineHeight = 1.6,
    this.letterSpacing = 0,
  });

  final String fontFamily;
  final double fontSize;
  final FontWeight fontWeight;
  final double lineHeight;
  final double letterSpacing;

  static Map<String, TypographyToken> defaults() => {
        'display-lg': const TypographyToken(fontFamily: 'Playfair Display', fontSize: 48, fontWeight: FontWeight.w700, lineHeight: 1.1, letterSpacing: -0.96),
        'display-lg-mobile': const TypographyToken(fontFamily: 'Playfair Display', fontSize: 36, fontWeight: FontWeight.w700, lineHeight: 1.2),
        'headline-md': const TypographyToken(fontFamily: 'Playfair Display', fontSize: 32, fontWeight: FontWeight.w600, lineHeight: 1.3),
        'headline-sm': const TypographyToken(fontFamily: 'Playfair Display', fontSize: 24, fontWeight: FontWeight.w600, lineHeight: 1.4),
        'body-lg': const TypographyToken(fontFamily: 'Inter', fontSize: 18, lineHeight: 1.6),
        'body-md': const TypographyToken(fontFamily: 'Inter', fontSize: 16, lineHeight: 1.6),
        'label-caps': const TypographyToken(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, lineHeight: 1, letterSpacing: 1.2),
      };

  TypographyToken merge(String prop, String value) {
    switch (prop) {
      case 'fontFamily':
        return TypographyToken(fontFamily: value, fontSize: fontSize, fontWeight: fontWeight, lineHeight: lineHeight, letterSpacing: letterSpacing);
      case 'fontSize':
        final size = value.endsWith('px') ? double.tryParse(value.replaceAll('px', '')) : double.tryParse(value);
        return TypographyToken(fontFamily: fontFamily, fontSize: size ?? fontSize, fontWeight: fontWeight, lineHeight: lineHeight, letterSpacing: letterSpacing);
      case 'fontWeight':
        final w = int.tryParse(value) ?? 400;
        return TypographyToken(fontFamily: fontFamily, fontSize: fontSize, fontWeight: FontWeight.values.firstWhere((e) => e.value == w, orElse: () => FontWeight.w400), lineHeight: lineHeight, letterSpacing: letterSpacing);
      case 'lineHeight':
        return TypographyToken(fontFamily: fontFamily, fontSize: fontSize, fontWeight: fontWeight, lineHeight: double.tryParse(value) ?? lineHeight, letterSpacing: letterSpacing);
      case 'letterSpacing':
        final ls = value.endsWith('em') ? (double.tryParse(value.replaceAll('em', '')) ?? 0) * fontSize : double.tryParse(value) ?? letterSpacing;
        return TypographyToken(fontFamily: fontFamily, fontSize: fontSize, fontWeight: fontWeight, lineHeight: lineHeight, letterSpacing: ls);
      default:
        return this;
    }
  }

  TextStyle toTextStyle(Color color) {
    final family = fontFamily.contains('Playfair') ? GoogleFonts.playfairDisplay : GoogleFonts.inter;
    return family(fontSize: fontSize, fontWeight: fontWeight, height: lineHeight, letterSpacing: letterSpacing, color: color);
  }
}

// ---------------------------------------------------------------------------
// Design system accessors (initialized via MoodscapeTheme.loadFromStitch)
// ---------------------------------------------------------------------------

class MoodscapeTheme {
  MoodscapeTheme._();

  static StitchDesignTokens _tokens = StitchDesignTokens.defaults();
  static bool get isLoadedFromStitch => _tokens.loadedFromExport;

  static Future<void> loadFromStitch({String? projectRoot}) async {
    _tokens = await StitchDesignTokens.loadFromExport(projectRoot: projectRoot);
  }

  static StitchDesignTokens get tokens => _tokens;

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final c = _tokens.colors;

    final primary = c['primary'] ?? _parseHex('#061b0e');
    final background = isDark ? (c['inverse-surface'] ?? _parseHex('#303030')) : (c['background'] ?? _parseHex('#fcf9f8'));
    final surface = isDark ? (c['primary-container'] ?? _parseHex('#1b3022')) : (c['surface'] ?? _parseHex('#fcf9f8'));
    final onSurface = isDark ? (c['inverse-on-surface'] ?? _parseHex('#f3f0f0')) : (c['on-surface'] ?? _parseHex('#1b1c1c'));

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: c['on-primary'] ?? Colors.white,
      primaryContainer: c['primary-container'] ?? _parseHex('#1b3022'),
      onPrimaryContainer: c['on-primary-container'] ?? _parseHex('#819986'),
      secondary: c['secondary'] ?? _parseHex('#5f5e5b'),
      onSecondary: c['on-secondary'] ?? Colors.white,
      secondaryContainer: c['secondary-container'] ?? _parseHex('#e5e2dd'),
      onSecondaryContainer: c['on-secondary-container'] ?? _parseHex('#656461'),
      tertiary: c['tertiary'] ?? _parseHex('#735c00'),
      onTertiary: c['on-tertiary'] ?? Colors.white,
      tertiaryContainer: c['tertiary-container'] ?? _parseHex('#cba72f'),
      onTertiaryContainer: c['on-tertiary-container'] ?? _parseHex('#4e3d00'),
      error: c['error'] ?? _parseHex('#ba1a1a'),
      onError: c['on-error'] ?? Colors.white,
      errorContainer: c['error-container'] ?? _parseHex('#ffdad6'),
      onErrorContainer: c['on-error-container'] ?? _parseHex('#93000a'),
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: c['on-surface-variant'] ?? _parseHex('#434843'),
      outline: c['outline'] ?? _parseHex('#737973'),
      outlineVariant: c['outline-variant'] ?? _parseHex('#c3c8c1'),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: AppTypography.textTheme(onSurface),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: surface.withValues(alpha: 0.7),
        foregroundColor: isDark ? (c['inverse-primary'] ?? _parseHex('#b4cdb8')) : primary,
        titleTextStyle: AppTypography.headlineMd.copyWith(color: isDark ? c['inverse-primary'] : primary),
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: isDark ? (c['surface-container-high'] ?? surface) : (c['surface-container-lowest'] ?? Colors.white),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: AppColors.cardBorder),
        ),
        shadowColor: AppShadows.ambient.color,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? c['surface-container'] : c['surface-container-low'],
        border: UnderlineInputBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sm)),
          borderSide: BorderSide(color: (c['outline'] ?? _parseHex('#737973')).withValues(alpha: 0.2)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sm)),
          borderSide: BorderSide(color: c['tertiary-container'] ?? _parseHex('#cba72f'), width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: AppColors.cardBorder),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: c['on-primary'],
          elevation: 0,
          shadowColor: AppShadows.goldGlow.color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full)),
        ),
      ),
    );
  }

  static Color parseHex(String hex) => _parseHex(hex);
}

Color _parseHex(String hex) {
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  return Color(int.parse(h, radix: 16));
}

/// Back-compat alias used across the app.
typedef AppTheme = MoodscapeTheme;

/// Colors — all hex values from Stitch; updated after [MoodscapeTheme.loadFromStitch].
abstract final class AppColors {
  static Color _c(String key, String hex) => MoodscapeTheme.tokens.color(key, _parseHex(hex));

  static Color get surface => _c('surface', '#fcf9f8');
  static Color get surfaceDim => _c('surface-dim', '#dcd9d9');
  static Color get surfaceContainerLowest => _c('surface-container-lowest', '#ffffff');
  static Color get surfaceContainerLow => _c('surface-container-low', '#f6f3f2');
  static Color get surfaceContainer => _c('surface-container', '#f0eded');
  static Color get surfaceContainerHigh => _c('surface-container-high', '#eae7e7');
  static Color get onSurface => _c('on-surface', '#1b1c1c');
  static Color get onSurfaceVariant => _c('on-surface-variant', '#434843');
  static Color get inverseSurface => _c('inverse-surface', '#303030');
  static Color get inverseOnSurface => _c('inverse-on-surface', '#f3f0f0');
  static Color get outline => _c('outline', '#737973');
  static Color get outlineVariant => _c('outline-variant', '#c3c8c1');
  static Color get primary => _c('primary', '#061b0e');
  static Color get onPrimary => _c('on-primary', '#ffffff');
  static Color get primaryContainer => _c('primary-container', '#1b3022');
  static Color get onPrimaryContainer => _c('on-primary-container', '#819986');
  static Color get inversePrimary => _c('inverse-primary', '#b4cdb8');
  static Color get secondary => _c('secondary', '#5f5e5b');
  static Color get secondaryContainer => _c('secondary-container', '#e5e2dd');
  static Color get onSecondaryContainer => _c('on-secondary-container', '#656461');
  static Color get tertiary => _c('tertiary', '#735c00');
  static Color get tertiaryContainer => _c('tertiary-container', '#cba72f');
  static Color get error => _c('error', '#ba1a1a');
  static Color get onError => _c('on-error', '#ffffff');
  static Color get errorContainer => _c('error-container', '#ffdad6');
  static Color get primaryFixed => _c('primary-fixed', '#d0e9d4');
  static Color get primaryFixedDim => _c('primary-fixed-dim', '#b4cdb8');
  static Color get secondaryFixed => _c('secondary-fixed', '#e5e2dd');
  static Color get tertiaryFixed => _c('tertiary-fixed', '#ffe088');
  static Color get tertiaryFixedDim => _c('tertiary-fixed-dim', '#e9c349');
  static Color get background => _c('background', '#fcf9f8');
  static Color get surfaceVariant => _c('surface-variant', '#e4e2e1');
  static Color get cardBorder => _c('secondary-container', '#e5e2dd');
  static Color get moodActiveBg => const Color(0xFFF0F4F1);
  static Color get glassFill => surface.withValues(alpha: 0.7);
  static Color get glassFillWhite => Colors.white.withValues(alpha: 0.7);
  static Color get ambientShadow => const Color(0x141B3022);
  static Color get goldGlow => tertiaryContainer.withValues(alpha: 0.3);
  static Color get vignetteForest => primary.withValues(alpha: 0.4);
}

abstract final class AppSpacing {
  static double _s(String key, double fallback) => MoodscapeTheme.tokens.spacing[key] ?? fallback;

  static double get unit => _s('unit', 8);
  static double get gutter => _s('gutter', 24);
  static double get marginMobile => _s('margin-mobile', 20);
  static double get marginDesktop => _s('margin-desktop', 64);
  static double get containerMax => _s('container-max', 1280);
  static double get headerHeight => 64;
  static double get cardRadius => AppRadius.card;
  static double get radiusXl => AppRadius.xl;
}

abstract final class AppRadius {
  static double _r(String key, double fallback) => MoodscapeTheme.tokens.radius[key] ?? fallback;

  static double get sm => _r('sm', 4);
  static double get md => _r('md', 12);
  static double get lg => _r('lg', 16);
  static double get xl => _r('xl', 24);
  static double get full => _r('full', 9999);
  static double get card => xl;
  static double get sheet => 40;
}

abstract final class AppShadows {
  static BoxShadow get ambient => BoxShadow(color: AppColors.ambientShadow, blurRadius: 40, offset: const Offset(0, 10));
  static BoxShadow get navTop => BoxShadow(color: AppColors.ambientShadow, blurRadius: 40, offset: const Offset(0, -10));
  static const goldGlow = BoxShadow(color: Color(0x4DCBA72F), blurRadius: 20);
  static List<BoxShadow> get card => [ambient];
  /// Selected / hovered interactive card (Stitch `0px 15px 45px`).
  static List<BoxShadow> get cardSelected => [
        BoxShadow(color: AppColors.ambientShadow, blurRadius: 45, offset: const Offset(0, 15)),
      ];
  static List<BoxShadow> get floating => [ambient, goldGlow];
}

abstract final class AppGradients {
  static RadialGradient get heroVignette => RadialGradient(
        colors: [Colors.transparent, AppColors.vignetteForest],
      );

  static LinearGradient get heroBottom => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, AppColors.primary.withValues(alpha: 0.4)],
        stops: const [0.6, 1],
      );

  static LinearGradient get sosEmergency => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [const Color(0xFF800000), AppColors.error, const Color(0xFF4D0000)],
      );

  static LinearGradient get sosResolved => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primaryContainer, AppColors.primary, Colors.black],
      );

  static RadialGradient get mistOverlay => RadialGradient(
        colors: [AppColors.secondaryFixed.withValues(alpha: 0.2), Colors.transparent],
      );

  static LinearGradient get dawn => LinearGradient(
        colors: [const Color(0xFFFFD088), AppColors.tertiaryFixedDim],
      );

  static LinearGradient get dusk => LinearGradient(
        colors: [AppColors.primaryContainer, AppColors.primary],
      );
}

abstract final class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration fadeInUp = Duration(milliseconds: 1200);
  static const Duration heroFloat = Duration(seconds: 20);
  static const Duration softPulse = Duration(seconds: 3);
  static const Duration bottomSheet = Duration(milliseconds: 400);
  static const Duration slideUpSpring = Duration(milliseconds: 600);
  static const Duration shimmer = Duration(seconds: 2);
  static const Duration scrollBounce = Duration(milliseconds: 2500);

  /// Page fade + slide (`fade-in slide-in-from-bottom-4 duration-700`).
  static const Duration pageTransition = Duration(milliseconds: 700);
  static const Offset pageSlideOffset = Offset(0, 0.05);

  /// Interactive card selection (`interactive-card` CSS, 300ms spring).
  static const double cardScaleSelected = 1.05;
  static const double cardScalePressed = 0.98;

  /// Favorite heart bounce on toggle.
  static const Duration heartBounce = Duration(milliseconds: 300);

  /// SOS atmospheric pulse ring (`emergency-pulse`, 2s).
  static const Duration sosPulseRing = Duration(seconds: 2);
  static const Duration sosCountdownTick = Duration(seconds: 1);
  static const Duration sosBackgroundTransition = Duration(milliseconds: 700);

  static const Curve fadeInUpCurve = Cubic(0.22, 1, 0.36, 1);
  static const Curve slideUpSpringCurve = Cubic(0.34, 1.56, 0.64, 1);
  static const Curve interactiveCardCurve = Cubic(0.34, 1.56, 0.64, 1);
  static const Curve bottomSheetCurve = Cubic(0.4, 0, 0.2, 1);
  static const Curve heartBounceCurve = interactiveCardCurve;
  static const Curve sosPulseRingCurve = Cubic(0.455, 0.03, 0.515, 0.955);
  static const Curve sosCountdownRingCurve = Curves.linear;
}

abstract final class AppTypography {
  static TypographyToken _t(String key) =>
      MoodscapeTheme.tokens.typography[key] ?? TypographyToken.defaults()[key]!;

  static TextStyle get displayLg => _t('display-lg').toTextStyle(AppColors.onSurface);
  static TextStyle get displayLgMobile => _t('display-lg-mobile').toTextStyle(AppColors.onSurface);
  static TextStyle get headlineMd => _t('headline-md').toTextStyle(AppColors.primary);
  static TextStyle get headlineSm => _t('headline-sm').toTextStyle(AppColors.primary);
  static TextStyle get bodyLg => _t('body-lg').toTextStyle(AppColors.onSurface);
  static TextStyle get bodyMd => _t('body-md').toTextStyle(AppColors.onSurface);
  static TextStyle get labelCaps => _t('label-caps').toTextStyle(AppColors.onSurface);

  static TextTheme textTheme(Color base) => TextTheme(
        displayLarge: _t('display-lg').toTextStyle(base),
        displayMedium: _t('display-lg-mobile').toTextStyle(base),
        headlineMedium: _t('headline-md').toTextStyle(AppColors.primary),
        headlineSmall: _t('headline-sm').toTextStyle(AppColors.primary),
        bodyLarge: _t('body-lg').toTextStyle(base),
        bodyMedium: _t('body-md').toTextStyle(base),
        labelSmall: _t('label-caps').toTextStyle(base),
      );
}

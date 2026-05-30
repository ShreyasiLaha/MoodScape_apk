import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens URIs in an external app (Maps, browser, SMS). Avoids [canLaunchUrl] on
/// Android 11+, which often returns false without manifest `<queries>`.
Future<bool> launchExternal(
  Uri uri, {
  LaunchMode mode = LaunchMode.externalApplication,
}) async {
  try {
    return await launchUrl(uri, mode: mode);
  } catch (_) {
    return false;
  }
}

/// Opens turn-by-turn / directions for a coordinate (Google Maps app or browser).
Future<bool> openMapDirections({
  required double latitude,
  required double longitude,
  String? label,
}) async {
  final lat = latitude.toString();
  final lng = longitude.toString();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final geo = Uri.parse(
      'geo:$lat,$lng?q=$lat,$lng'
      '${label != null && label.isNotEmpty ? '(${Uri.encodeComponent(label)})' : ''}',
    );
    if (await launchExternal(geo)) return true;

    final navigation = Uri.parse('google.navigation:q=$lat,$lng');
    if (await launchExternal(navigation)) return true;
  }

  final web = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
  );
  return launchExternal(web);
}

Future<bool> launchSmsUri({required String phones, required String body}) async {
  final uri = Uri.parse('sms:$phones?body=${Uri.encodeComponent(body)}');
  return launchExternal(uri);
}

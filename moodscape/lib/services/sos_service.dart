import 'dart:async';

import 'package:url_launcher/url_launcher.dart';

import '../models/location_data.dart';
import '../models/sos_contact.dart';
import '../utils/constants.dart';

enum SosStatus { idle, countingDown, alertSent, cancelled }

class SosService {
  SosStatus status = SosStatus.idle;
  int secondsRemaining = AppConstants.sosCountdownSeconds;
  Timer? _timer;
  final _statusController = StreamController<SosStatus>.broadcast();
  final _tickController = StreamController<int>.broadcast();

  List<SosContact> _contacts = const [];
  LocationData? _location;

  Stream<SosStatus> get statusStream => _statusController.stream;
  Stream<int> get tickStream => _tickController.stream;

  void configure({
    required List<SosContact> contacts,
    required LocationData location,
  }) {
    _contacts = contacts;
    _location = location;
  }

  void startCountdown() {
    _timer?.cancel();
    secondsRemaining = AppConstants.sosCountdownSeconds;
    status = SosStatus.countingDown;
    _statusController.add(status);
    _tickController.add(secondsRemaining);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      secondsRemaining -= 1;
      _tickController.add(secondsRemaining);
      if (secondsRemaining <= 0) {
        t.cancel();
        sendAlert();
      }
    });
  }

  /// Marks alert as sent. Does not open SMS — user taps Send SMS explicitly.
  Future<void> sendAlert({
    List<SosContact> contacts = const [],
    LocationData? location,
  }) async {
    _timer?.cancel();
    _contacts = contacts.isNotEmpty ? contacts : _contacts;
    _location = location ?? _location;
    status = SosStatus.alertSent;
    _statusController.add(status);
  }

  void sendNow() {
    _timer?.cancel();
    sendAlert();
  }

  void cancelCountdown() {
    _timer?.cancel();
    status = SosStatus.cancelled;
    _statusController.add(status);
  }

  void reset() {
    _timer?.cancel();
    status = SosStatus.idle;
    secondsRemaining = AppConstants.sosCountdownSeconds;
    _statusController.add(status);
  }

  String smsBody({LocationData? location}) {
    final loc = location ?? _location ?? LocationData.fallback;
    final mapsLink =
        'https://maps.google.com/?q=${loc.latitude},${loc.longitude}';
    return 'MoodScape SOS: I need help. My location: $mapsLink (${loc.displayName})';
  }

  Future<void> openSms({
    List<SosContact> contacts = const [],
    LocationData? location,
  }) async {
    final list = contacts.isNotEmpty ? contacts : _contacts;
    if (list.isEmpty) return;

    final body = smsBody(location: location);
    final phones = list
        .map((c) => c.phone.replaceAll(RegExp(r'[^\d+]'), ''))
        .where((p) => p.isNotEmpty)
        .join(',');

    if (phones.isEmpty) return;

    final sms = Uri.parse('sms:$phones?body=${Uri.encodeComponent(body)}');
    if (await canLaunchUrl(sms)) {
      await launchUrl(sms);
    }
  }

  void dispose() {
    _timer?.cancel();
    _statusController.close();
    _tickController.close();
  }
}

import 'sos_contact.dart';
import '../utils/constants.dart';

class UserSettings {
  const UserSettings({
    this.contacts = const [
      SosContact(name: 'Elena Vance', phone: '+15559241021', isPrimary: true),
      SosContact(name: 'Partner', phone: '+15550000002'),
    ],
    this.safetyPin = AppConstants.defaultSafetyPin,
    this.shareLiveLocation = true,
  });

  final List<SosContact> contacts;
  final String safetyPin;
  final bool shareLiveLocation;

  UserSettings copyWith({
    List<SosContact>? contacts,
    String? safetyPin,
    bool? shareLiveLocation,
  }) {
    return UserSettings(
      contacts: contacts ?? this.contacts,
      safetyPin: safetyPin ?? this.safetyPin,
      shareLiveLocation: shareLiveLocation ?? this.shareLiveLocation,
    );
  }
}

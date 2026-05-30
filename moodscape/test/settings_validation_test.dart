import 'package:flutter_test/flutter_test.dart';
import 'package:moodscape/utils/settings_validation.dart';

void main() {
  group('SettingsValidation', () {
    test('user name required and max length', () {
      expect(SettingsValidation.userName(''), isNotNull);
      expect(SettingsValidation.userName('Alex'), isNull);
      expect(SettingsValidation.userName('a' * 51), isNotNull);
    });

    test('phone digits only 10-15', () {
      expect(SettingsValidation.phone('123456789'), isNotNull);
      expect(SettingsValidation.phone('1234567890'), isNull);
      expect(SettingsValidation.phone('123456789012345'), isNull);
      expect(SettingsValidation.phone('1234567890123456'), isNotNull);
    });

    test('optional PIN 4-6 digits', () {
      expect(SettingsValidation.pinOptional(''), isNull);
      expect(SettingsValidation.pinOptional('8842'), isNull);
      expect(SettingsValidation.pinOptional('123'), isNotNull);
      expect(SettingsValidation.pinConfirm(pin: '8842', confirm: '8842'), isNull);
      expect(SettingsValidation.pinConfirm(pin: '8842', confirm: '0000'), isNotNull);
    });
  });
}

/// Alias used in Phase 2 spec (`SOSContact`).
typedef SOSContact = SosContact;

class SosContact {
  const SosContact({
    required this.name,
    required this.phone,
    this.isPrimary = false,
  });

  final String name;
  final String phone;
  final bool isPrimary;

  SosContact copyWith({String? name, String? phone, bool? isPrimary}) {
    return SosContact(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'isPrimary': isPrimary,
      };

  factory SosContact.fromJson(Map<String, dynamic> json) => SosContact(
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        isPrimary: json['isPrimary'] as bool? ?? false,
      );
}

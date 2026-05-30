import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/sos_contact.dart';
import '../providers/app_state.dart';
import '../utils/constants.dart';
import '../utils/settings_validation.dart';
import 'shared_ui.dart';

class SettingsOverlay extends StatefulWidget {
  const SettingsOverlay({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _ContactFields {
  _ContactFields({required this.name, required this.phone});

  final TextEditingController name;
  final TextEditingController phone;

  factory _ContactFields.fromContact(SosContact contact) => _ContactFields(
        name: TextEditingController(text: contact.name),
        phone: TextEditingController(text: SettingsValidation.digitsOnly(contact.phone)),
      );

  factory _ContactFields.empty() => _ContactFields(name: TextEditingController(), phone: TextEditingController());

  void dispose() {
    name.dispose();
    phone.dispose();
  }
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _userNameController;
  late final TextEditingController _pinController;
  late final TextEditingController _pinConfirmController;
  late List<_ContactFields> _contacts;

  bool _saving = false;
  bool _obscurePin = true;
  bool _obscureConfirm = true;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _userNameController = TextEditingController(text: state.userName);
    _pinController = TextEditingController(text: state.sosPin ?? '');
    _pinConfirmController = TextEditingController(text: state.sosPin ?? '');

    final loaded = state.emergencyContacts;
    if (loaded.isEmpty) {
      _contacts = [_ContactFields.empty()];
    } else {
      _contacts = loaded.take(SettingsValidation.maxContacts).map(_ContactFields.fromContact).toList();
    }
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _pinController.dispose();
    _pinConfirmController.dispose();
    for (final c in _contacts) {
      c.dispose();
    }
    super.dispose();
  }

  void _addContact() {
    if (_contacts.length >= SettingsValidation.maxContacts) return;
    setState(() => _contacts.add(_ContactFields.empty()));
  }

  void _removeContact(int index) {
    if (_contacts.length <= 1) return;
    setState(() {
      _contacts[index].dispose();
      _contacts.removeAt(index);
    });
  }

  bool _validateForm() {
    final nameError = SettingsValidation.userName(_userNameController.text);
    if (nameError != null) {
      setState(() => _formError = nameError);
      return false;
    }

    for (var i = 0; i < _contacts.length; i++) {
      final contact = _contacts[i];
      final cName = SettingsValidation.contactName(contact.name.text);
      final cPhone = SettingsValidation.phone(contact.phone.text);
      if (cName != null || cPhone != null) {
        setState(() => _formError = cName ?? 'Contact ${i + 1}: $cPhone');
        return false;
      }
    }

    final pin = _pinController.text.trim();
    final confirm = _pinConfirmController.text.trim();
    final pinError = SettingsValidation.pinOptional(pin) ??
        SettingsValidation.pinConfirm(pin: pin, confirm: confirm);
    if (pinError != null) {
      setState(() => _formError = pinError);
      return false;
    }

    setState(() => _formError = null);
    return true;
  }

  Future<void> _save() async {
    if (!_validateForm()) return;

    setState(() => _saving = true);
    final state = context.read<AppState>();

    final contacts = _contacts.asMap().entries.map((e) {
      return SosContact(
        name: e.value.name.text.trim(),
        phone: SettingsValidation.digitsOnly(e.value.phone.text),
        isPrimary: e.key == 0,
      );
    }).toList();

    await state.saveSafetySettings(
      contacts: contacts,
      pin: _pinController.text.trim(),
      name: _userNameController.text.trim(),
    );

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved')),
      );
      widget.onClose();
    }
  }

  void _previewTestAlert() {
    final state = context.read<AppState>();
    final message = state.sos.smsBody(location: state.location);
    final contacts = _contacts
        .where((c) => c.name.text.trim().isNotEmpty && c.phone.text.trim().isNotEmpty)
        .map((c) => '${c.name.text.trim()} (${SettingsValidation.digitsOnly(c.phone.text)})')
        .join('\n');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emergency_share, color: AppColors.error),
            const SizedBox(width: 8),
            Text('SOS Preview', style: AppTypography.headlineSm.copyWith(fontSize: 20)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This is the message that would be sent with your live location:',
                style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(message, style: AppTypography.bodyMd),
              ),
              if (contacts.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'NOTIFY',
                  style: AppTypography.labelCaps.copyWith(
                    fontSize: 10,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(contacts, style: AppTypography.bodyMd),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(imageUrl: AppConstants.settingsBackdrop, fit: BoxFit.cover),
        Container(color: AppColors.primary.withValues(alpha: 0.2)),
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [Colors.transparent, AppColors.primary.withValues(alpha: 0.05)],
            ),
          ),
        ),
        GestureDetector(onTap: widget.onClose, child: Container(color: Colors.black26)),
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.marginMobile),
            child: Form(
              key: _formKey,
              child: GlassPanel(
                useWhiteFill: true,
                borderRadius: BorderRadius.circular(24),
                padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(onClose: widget.onClose),
                      const SizedBox(height: 24),
                      _InfoBanner(),
                      const SizedBox(height: 28),
                      _SectionLabel('YOUR NAME'),
                      const SizedBox(height: 12),
                      _StitchTextField(
                        controller: _userNameController,
                        label: 'Your Name',
                        hint: 'How should we address you?',
                        maxLength: SettingsValidation.userNameMaxLength,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) => setState(() => _formError = null),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const _SectionLabel('EMERGENCY CONTACTS'),
                          if (_contacts.length < SettingsValidation.maxContacts)
                            TextButton.icon(
                              onPressed: _addContact,
                              icon: const Icon(Icons.add, size: 18),
                              label: Text(
                                'ADD',
                                style: AppTypography.labelCaps.copyWith(fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Up to ${SettingsValidation.maxContacts} contacts (numbers only, 10–15 digits).',
                        style: AppTypography.bodyMd.copyWith(
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._contacts.asMap().entries.map((entry) {
                        final index = entry.key;
                        final contact = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: index < _contacts.length - 1 ? 20 : 0),
                          child: _ContactCard(
                            index: index,
                            nameController: contact.name,
                            phoneController: contact.phone,
                            canRemove: _contacts.length > 1,
                            onRemove: () => _removeContact(index),
                            onChanged: () => setState(() => _formError = null),
                          ),
                        );
                      }),
                      const SizedBox(height: 28),
                      Divider(color: AppColors.cardBorder, height: 1),
                      const SizedBox(height: 24),
                      const _SectionLabel('CANCELLATION SECURITY'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StitchTextField(
                              controller: _pinController,
                              label: 'Safety PIN',
                              hint: 'Optional',
                              obscureText: _obscurePin,
                              maxLength: SettingsValidation.pinMaxLength,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              textAlign: TextAlign.center,
                              letterSpacing: 6,
                              suffix: IconButton(
                                icon: Icon(_obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                onPressed: () => setState(() => _obscurePin = !_obscurePin),
                              ),
                              onChanged: (_) => setState(() => _formError = null),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StitchTextField(
                              controller: _pinConfirmController,
                              label: 'Confirm PIN',
                              hint: 'Repeat PIN',
                              obscureText: _obscureConfirm,
                              maxLength: SettingsValidation.pinMaxLength,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              textAlign: TextAlign.center,
                              letterSpacing: 6,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                              onChanged: (_) => setState(() => _formError = null),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Optional 4–6 digit PIN used to verify identity when cancelling an active SOS alert.',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppColors.onSurfaceVariant.withValues(alpha: 0.75),
                        ),
                      ),
                      if (_formError != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _formError!,
                          style: TextStyle(color: AppColors.error, fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _previewTestAlert,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                side: BorderSide(color: AppColors.tertiaryContainer, width: 2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              icon: Icon(Icons.emergency_share, color: AppColors.tertiary),
                              label: Text(
                                'TEST ALERT',
                                style: AppTypography.labelCaps.copyWith(color: AppColors.tertiary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              icon: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.verified_user),
                              label: Text(
                                _saving ? 'SAVING...' : 'SAVE CHANGES',
                                style: AppTypography.labelCaps.copyWith(
                                  color: AppColors.onPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.shield, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text('Safety & Contacts', style: AppTypography.headlineSm)),
        IconButton(
          onPressed: onClose,
          style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.04)),
          icon: Icon(Icons.close, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryFixed.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your safety is our priority. Contacts will be notified only during SOS.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.labelCaps.copyWith(
        color: AppColors.onSurfaceVariant,
        letterSpacing: 0.12,
        fontSize: 11,
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.index,
    required this.nameController,
    required this.phoneController,
    required this.canRemove,
    required this.onRemove,
    required this.onChanged,
  });

  final int index;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'CONTACT ${index + 1}',
                style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.outline),
              ),
              const Spacer(),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(Icons.remove_circle_outline, color: AppColors.error, size: 22),
                  tooltip: 'Remove contact',
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StitchTextField(
                  controller: nameController,
                  label: 'Name',
                  hint: 'Contact name',
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StitchTextField(
                  controller: phoneController,
                  label: 'Phone',
                  hint: '10–15 digits',
                  keyboardType: TextInputType.phone,
                  maxLength: SettingsValidation.phoneMaxDigits,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StitchTextField extends StatelessWidget {
  const _StitchTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.textAlign,
    this.letterSpacing,
    this.textCapitalization = TextCapitalization.none,
    this.suffix,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign? textAlign;
  final double? letterSpacing;
  final TextCapitalization textCapitalization;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textAlign: textAlign ?? TextAlign.start,
          textCapitalization: textCapitalization,
          style: AppTypography.bodyMd.copyWith(letterSpacing: letterSpacing),
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            filled: true,
            fillColor: AppColors.surfaceContainerLowest,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            enabledBorder: UnderlineInputBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              borderSide: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.6), width: 2),
            ),
            focusedBorder: UnderlineInputBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              borderSide: BorderSide(color: AppColors.tertiaryContainer, width: 2),
            ),
            suffixIcon: suffix,
          ),
          onChanged: onChanged,
        ),
        Positioned(
          left: 12,
          top: -8,
          child: Container(
            color: AppColors.surfaceContainerLowest,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.08,
                color: AppColors.outline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

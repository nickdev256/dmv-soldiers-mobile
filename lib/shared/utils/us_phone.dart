import 'package:flutter/services.dart';

/// US phone numbers: clean up what the fan typed, check it is a real US
/// number, and show it the American way, e.g. (202) 555-0147.
///
/// Numbers typed with a "+" and another country code are still accepted
/// (for fans abroad) and are passed through unchanged.
abstract final class UsPhone {
  /// Example shown in hints and error messages.
  static const example = '(202) 555-0147';

  /// The number in E.164 form for Supabase, e.g. "+12025550147".
  /// Returns null if it is not a valid number.
  static String? toE164(String input) {
    var value = input.trim();
    if (value.startsWith('00')) value = '+${value.substring(2)}';
    final digits = value.replaceAll(RegExp(r'\D'), '');

    // International number typed with its own country code.
    if (value.startsWith('+') && !digits.startsWith('1')) {
      return RegExp(r'^[1-9]\d{7,14}$').hasMatch(digits) ? '+$digits' : null;
    }

    final national = digits.length == 11 && digits.startsWith('1')
        ? digits.substring(1)
        : digits;
    return _isValidNational(national) ? '+1$national' : null;
  }

  static bool isValid(String input) => toE164(input) != null;

  /// "(202) 555-0147" for US numbers; anything else is shown as stored.
  static String display(String? stored) {
    if (stored == null || stored.isEmpty) return '';
    final e164 = toE164(stored);
    if (e164 == null || !e164.startsWith('+1')) return stored;
    final n = e164.substring(2);
    return '(${n.substring(0, 3)}) ${n.substring(3, 6)}-${n.substring(6)}';
  }

  /// North American numbers: 10 digits; area code and exchange can't
  /// start with 0 or 1.
  static bool _isValidNational(String n) =>
      RegExp(r'^[2-9]\d{2}[2-9]\d{6}$').hasMatch(n);
}

/// Formats a US number while it is typed: 2025550147 -> (202) 555-0147.
/// Leaves numbers that start with "+" (other countries) alone.
class UsPhoneInputFormatter extends TextInputFormatter {
  const UsPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.startsWith('+')) return newValue;

    var digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('1')) {
      digits = digits.substring(1);
    }
    if (digits.length > 10) digits = digits.substring(0, 10);

    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 0) b.write('(');
      if (i == 3) b.write(') ');
      if (i == 6) b.write('-');
      b.write(digits[i]);
    }
    final formatted = b.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Phone numbers typed as a country dial code (picked from a list) plus
/// the local number.
abstract final class IntlPhone {
  /// The number in E.164 form, e.g. dial code "44" + "07700 900123"
  /// gives "+447700900123". Null if it can't be a real number.
  static String? toE164(String dialCode, String local) {
    if (dialCode == '1') return UsPhone.toE164(local);
    // Most countries write a leading 0 locally that is dropped abroad.
    final digits = local
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    final total = dialCode.length + digits.length;
    if (digits.length < 4 || total < 8 || total > 15) return null;
    return '+$dialCode$digits';
  }

  static bool isValid(String dialCode, String local) =>
      toE164(dialCode, local) != null;
}

/// Digits and spaces only, at most 15 digits.
class DigitsPhoneInputFormatter extends TextInputFormatter {
  const DigitsPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = newValue.text.replaceAll(RegExp(r'[^\d ]'), '');
    if (cleaned.replaceAll(' ', '').length > 15) return oldValue;
    if (cleaned == newValue.text) return newValue;
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}

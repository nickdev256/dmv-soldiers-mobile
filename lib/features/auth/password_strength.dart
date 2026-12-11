/// Password rules from the design: 8+ characters, 1 uppercase, 1 symbol.
class PasswordStrength {
  const PasswordStrength._(this.hasLength, this.hasUppercase, this.hasSymbol);

  factory PasswordStrength.of(String password) => PasswordStrength._(
    password.length >= 8,
    password.contains(RegExp('[A-Z]')),
    password.contains(RegExp(r'[^A-Za-z0-9\s]')),
  );

  final bool hasLength;
  final bool hasUppercase;
  final bool hasSymbol;

  /// 0–3: how many of the three rules are met.
  int get score => [hasLength, hasUppercase, hasSymbol].where((r) => r).length;

  bool get meetsAll => score == 3;

  String get label => switch (score) {
    3 => 'STRONG PASSKEY',
    2 => 'GOOD',
    1 => 'WEAK',
    _ => '',
  };
}

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

bool isValidEmail(String email) => _emailPattern.hasMatch(email.trim());

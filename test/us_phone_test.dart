import 'package:dmv_soldiers/shared/utils/us_phone.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('US numbers in any common format become +1 numbers', () {
    for (final input in [
      '2025550147',
      '(202) 555-0147',
      '202-555-0147',
      '202.555.0147',
      '1 202 555 0147',
      '+1 (202) 555-0147',
      '0012025550147',
    ]) {
      expect(UsPhone.toE164(input), '+12025550147', reason: input);
    }
  });

  test('rejects numbers that are not real US numbers', () {
    for (final input in ['555-0147', '0125550147', '2021550147', 'abc', '']) {
      expect(UsPhone.isValid(input), isFalse, reason: input);
    }
  });

  test('fans abroad can still use their own country code', () {
    expect(UsPhone.toE164('+44 7700 900123'), '+447700900123');
  });

  test('shows numbers the American way', () {
    expect(UsPhone.display('+12025550147'), '(202) 555-0147');
    expect(UsPhone.display('0758722595'), '0758722595'); // left as stored
  });

  test('formats while typing', () {
    const f = UsPhoneInputFormatter();
    String type(String s) => f
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: s))
        .text;
    expect(type('202'), '(202');
    expect(type('2025'), '(202) 5');
    expect(type('2025550147'), '(202) 555-0147');
    expect(type('120255501479'), '(202) 555-0147');
    expect(type('+44 7700'), '+44 7700');
  });

  test('numbers from a picked country become + numbers', () {
    expect(IntlPhone.toE164('1', '(202) 555-0147'), '+12025550147');
    expect(IntlPhone.toE164('44', '07700 900123'), '+447700900123');
    expect(IntlPhone.toE164('256', '0758 722595'), '+256758722595');
    expect(IntlPhone.toE164('234', '803 123 4567'), '+2348031234567');
    expect(IntlPhone.isValid('44', '123'), isFalse);
    expect(IntlPhone.isValid('1', '555-0147'), isFalse);
  });

  test('other countries: digits and spaces only', () {
    const f = DigitsPhoneInputFormatter();
    String type(String s) => f
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: s))
        .text;
    expect(type('0758-722 595'), '0758722 595');
    expect(type('07700 900123'), '07700 900123');
  });
}

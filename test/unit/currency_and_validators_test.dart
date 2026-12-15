import 'package:flutter_test/flutter_test.dart';
import 'package:vyapariq/core/utils/currency_formatter.dart';
import 'package:vyapariq/core/utils/validators.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats paise into Indian numbering system', () {
      expect(CurrencyFormatter.formatPaise(1850000, showDecimals: false), '₹18,500');
      expect(CurrencyFormatter.formatPaise(48500000, showDecimals: false), '₹4,85,000');
      expect(CurrencyFormatter.formatPaise(12345678), '₹1,23,456.78');
    });
  });

  group('Validators', () {
    test('validates email addresses', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('invalid'), 'Enter a valid email address');
      expect(Validators.email('keshav@vyapariq.com'), isNull);
    });

    test('validates Indian phone numbers', () {
      expect(Validators.phone(''), 'Phone number is required');
      expect(Validators.phone('12345'), 'Enter a valid 10-digit phone number');
      expect(Validators.phone('9876543210'), isNull);
    });
  });
}

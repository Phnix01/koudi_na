import 'package:flutter_test/flutter_test.dart';
import 'package:koudi_na/core/constants/devises.dart';

void main() {
  test('la devise proposée suit le pays du téléphone', () {
    final attendu = {
      'NE': 'XOF', 'SN': 'XOF', 'CM': 'XAF', 'FR': 'EUR', 'BE': 'EUR', 'US': 'USD', //
      'CA': 'CAD', 'GB': 'GBP', 'CH': 'CHF', 'MA': 'MAD', 'DZ': 'DZD', 'TN': 'TND', //
      'NG': 'NGN', 'GH': 'GHS', 'EC': 'USD', 'ne': 'XOF',
    };
    for (final MapEntry(key: pays, value: devise) in attendu.entries) {
      expect(deviseDuPays(pays).code, devise, reason: pays);
    }
  });

  test('pays inconnu ou absent : FCFA', () {
    for (final pays in [null, '', 'ZZ', 'EU', 'XK1']) {
      expect(deviseDuPays(pays).code, deviseParDefautCode, reason: '$pays');
    }
  });
}

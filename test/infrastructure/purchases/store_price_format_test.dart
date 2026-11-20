// The yearly plan's monthly equivalent in the store price's own shape
// (ported from Rotori).

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/infrastructure/purchases/store_price_format.dart';

void main() {
  test('virgül ondalıklı TL', () {
    expect(formatLikeStorePrice('₺499,99', 499.99 / 12), '₺41,67');
  });

  test('nokta ondalıklı dolar', () {
    expect(formatLikeStorePrice('\$9.99', 9.99 / 12), '\$0.83');
  });

  test('ondalıksız yen, binlik ayırıcı korunur', () {
    expect(formatLikeStorePrice('¥1,500', 1500 / 12), '¥125');
    expect(formatLikeStorePrice('¥15,000', 15000 / 12), '¥1,250');
  });

  test('sembol sonda ve nokta binlik', () {
    expect(formatLikeStorePrice('1.500 ¥', 1500 / 12), '125 ¥');
    expect(formatLikeStorePrice('Rp 199.000', 199000 / 12), 'Rp 16.583');
  });

  test('sondaki sembol ve virgül ondalık', () {
    expect(formatLikeStorePrice('9,99 €', 9.99 / 12), '0,83 €');
  });

  test('sayı yoksa metin aynen döner', () {
    expect(formatLikeStorePrice('Free', 1), 'Free');
  });
}

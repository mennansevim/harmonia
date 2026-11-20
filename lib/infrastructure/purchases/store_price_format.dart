/// Writes [amount] in the shape of the store's own price text (ported from
/// Rotori).
///
/// StoreKit and Play give a localised price string (`₺599,99`, `$9.99`,
/// `¥1,500`) and a raw number; there is no currency formatter in the app.
/// The symbol position, decimal separator and number of decimals are read
/// from the store's text, so the yearly plan's monthly equivalent looks like
/// the store's price in every country. Only store amounts are reshaped here;
/// no price is ever written by the app itself.
String formatLikeStorePrice(String storePrice, double amount) {
  final match = RegExp(r'\d[\d.,\s  ]*\d|\d').firstMatch(storePrice);
  if (match == null) return storePrice;
  final number = match.group(0)!;

  // Exactly two digits after the last separator: decimals (499,99 / 9.99);
  // otherwise the separator groups thousands (1,500 / 1.500).
  final lastSep = number.lastIndexOf(RegExp(r'[.,]'));
  final hasDecimals = lastSep >= 0 && number.length - lastSep - 1 == 2;
  final decimalSep = hasDecimals ? number[lastSep] : null;
  final groupSep = hasDecimals
      ? (decimalSep == ',' ? '.' : ',')
      : (lastSep >= 0 ? number[lastSep] : null);

  final fixed = amount.toStringAsFixed(hasDecimals ? 2 : 0);
  final parts = fixed.split('.');
  final whole = _group(parts[0], groupSep);
  final formatted = hasDecimals ? '$whole$decimalSep${parts[1]}' : whole;
  return storePrice.replaceRange(match.start, match.end, formatted);
}

String _group(String digits, String? sep) {
  if (sep == null || digits.length <= 3) return digits;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(sep);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Formats minor units without `intl`, so both apps print the same text.
/// Covers the currencies the demo offers; others print as "123.45 XYZ".
String formatMoney(int minor, String currency) {
  final spec = _specs[currency];
  final digits = spec?.digits ?? 2;
  final negative = minor < 0;
  final v = minor.abs();
  final unit = _pow10(digits);
  final whole = v ~/ unit;
  final frac = v % unit;
  final wholeStr = _group(whole);
  final number = digits == 0 ? wholeStr : '$wholeStr.${frac.toString().padLeft(digits, '0')}';
  final body = spec == null ? '$number $currency' : '${spec.symbol}$number';
  return negative ? '-$body' : body;
}

/// Parses user input like "12.99" or "12,99" into minor units. Null when it
/// isn't a non-negative amount.
int? parseMoney(String input, String currency) {
  final digits = _specs[currency]?.digits ?? 2;
  final s = input.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (s.isEmpty) return null;
  final m = RegExp(r'^(\d{1,9})(?:\.(\d*))?$').firstMatch(s);
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  var frac = m.group(2) ?? '';
  if (frac.length > digits) return null;
  frac = frac.padRight(digits, '0');
  return whole * _pow10(digits) + (frac.isEmpty ? 0 : int.parse(frac));
}

/// The currencies the pickers offer.
const supportedCurrencies = ['EUR', 'USD', 'GBP', 'BDT', 'INR', 'JPY'];

final class _Spec {
  const _Spec(this.symbol, {this.digits = 2});
  final String symbol;
  final int digits;
}

const _specs = {
  'EUR': _Spec('€'),
  'USD': _Spec(r'$'),
  'GBP': _Spec('£'),
  'BDT': _Spec('৳'),
  'INR': _Spec('₹'),
  'JPY': _Spec('¥', digits: 0),
};

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

String _group(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// [minor] as a plain number for an input field: "12.99", "1500".
String amountText(int minor, String currency) {
  final digits = _specs[currency]?.digits ?? 2;
  final unit = _pow10(digits);
  return digits == 0
      ? '$minor'
      : '${minor ~/ unit}.${(minor % unit).toString().padLeft(digits, '0')}';
}

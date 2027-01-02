/// The largest amount that can be entered, in rupees: 100 crore.
const mostRupees = 1000000000;

/// "₹1,25,000", or "₹1,250.50" when there are paise.
String rupees(int paise) {
  final whole = '${paise.abs() ~/ 100}', part = paise.abs() % 100;
  var text = whole.length <= 3 ? whole : whole.substring(whole.length - 3);
  // After the last three digits Indian commas come every two.
  for (var end = whole.length - 3; end > 0; end -= 2) {
    text = '${whole.substring(end < 2 ? 0 : end - 2, end)},$text';
  }
  return '${paise < 0 ? '−' : ''}₹$text${part == 0 ? '' : '.${'$part'.padLeft(2, '0')}'}';
}

/// "125000", or "1250.50": what stands in a field while it is being changed.
String plainRupees(int paise) => rupees(paise).replaceAll(RegExp('[₹,]'), '');

const _times = {
  'k': 1000, 'thousand': 1000, //
  'l': 100000, 'lac': 100000, 'lacs': 100000, 'lakh': 100000, 'lakhs': 100000,
  'cr': 10000000, 'crore': 10000000, 'crores': 10000000,
};
final _amount = RegExp(
  r'^(?:₹|rs\.?|inr)?\s*(\d+|\d{1,3}(?:,\d{2,3})*,\d{3})?(?:\.(\d*))?\s*(k|thousand|l|lacs?|lakhs?|cr|crores?)?\s*(?:rupees?|rs\.?)?\s*(?:/-)?$',
);

/// Reads "1,250.50", "₹250", "2k" or "1.5 lakh" as paise. Null when it is not an amount.
int? parseRupees(String text) {
  final m = _amount.firstMatch(text.trim().toLowerCase());
  if (m == null) return null;
  final whole = (m[1] ?? '').replaceAll(',', ''), part = m[2] ?? '';
  if (whole.isEmpty && part.isEmpty || whole.length + part.length > 12) return null;
  // Counted in whole numbers all the way, so nothing is rounded.
  var small = int.parse('$whole$part') * 100 * (_times[m[3]] ?? 1);
  for (var i = 0; i < part.length; i++) {
    if (small % 10 != 0) return null;
    small ~/= 10;
  }
  return small > mostRupees * 100 ? null : small;
}

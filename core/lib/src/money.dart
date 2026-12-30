const _arabic = '٠١٢٣٤٥٦٧٨٩';
const _persian = '۰۱۲۳۴۵۶۷۸۹';

/// The largest amount one field may hold: ten million pounds.
const maxMoney = 1000000000;

/// Turns the digits of an Arabic keyboard into 0-9.
String latinDigits(String text) => text.splitMapJoin(
  RegExp('[$_arabic$_persian]'),
  onMatch: (m) {
    final at = _arabic.indexOf(m[0]!);
    return '${at >= 0 ? at : _persian.indexOf(m[0]!)}';
  },
);

/// Reads an amount that a person typed in pounds, such as `12`, `12.5`,
/// `1,250.75` or `١٢٫٥`, and returns piastres. Returns null when it is not an amount.
int? parsePounds(String text) {
  final clean = latinDigits(text.trim()).replaceAll('٫', '.').replaceAll(RegExp('[,٬ ]'), '');
  final match = RegExp(r'^(\d{1,8})(?:\.(\d{0,2}))?$').firstMatch(clean);
  if (match == null) return null;
  final piastres = int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return piastres <= maxMoney ? piastres : null;
}

/// Reads a whole number, also with Arabic digits.
int? parseCount(String text) {
  final clean = latinDigits(text.trim()).replaceAll(RegExp('[,٬ ]'), '');
  return RegExp(r'^\d{1,9}$').hasMatch(clean) ? int.parse(clean) : null;
}

/// 1,250 out of 125075 piastres. The sign is left out.
String poundsPart(int piastres) => (piastres.abs() ~/ 100).toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

/// 75 out of 125075 piastres.
String piastresPart(int piastres) => (piastres.abs() % 100).toString().padLeft(2, '0');

/// `1,250.75`, `-3.00`. Always two decimals, so columns line up.
String formatPounds(int piastres) =>
    '${piastres < 0 ? '-' : ''}${poundsPart(piastres)}.${piastresPart(piastres)}';

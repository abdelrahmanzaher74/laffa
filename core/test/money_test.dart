import 'package:laffa_core/laffa_core.dart';
import 'package:test/test.dart';

void main() {
  test('reads amounts the way people type them', () {
    expect(parsePounds('12'), 1200);
    expect(parsePounds('12.5'), 1250);
    expect(parsePounds('12.05'), 1205);
    expect(parsePounds(' 1,250.75 '), 125075);
    expect(parsePounds('١٢٫٥'), 1250);
    expect(parsePounds('١٬٢٥٠٫٧٥'), 125075);
    expect(parsePounds('۱۲'), 1200);
    expect(parsePounds('0.1'), 10);
    expect(parsePounds('7.'), 700);
  });

  test('refuses what is not an amount', () {
    for (final text in ['', '.', '.5', '-3', '1.234', 'abc', '1.2.3', '99999999999', '1e5']) {
      expect(parsePounds(text), isNull, reason: text);
    }
    expect(parsePounds('10000000'), maxMoney);
    expect(parsePounds('10000000.01'), isNull);
  });

  test('writes amounts with two decimals', () {
    expect(formatPounds(0), '0.00');
    expect(formatPounds(5), '0.05');
    expect(formatPounds(125075), '1,250.75');
    expect(formatPounds(100000000), '1,000,000.00');
    expect(formatPounds(-305), '-3.05');
  });

  test('every amount survives being written and read again', () {
    for (var piastres = 0; piastres < 300000; piastres += 7) {
      expect(parsePounds(formatPounds(piastres)), piastres);
    }
  });

  test('counts', () {
    expect(parseCount('٤٨'), 48);
    expect(parseCount('1,200'), 1200);
    expect(parseCount('4.5'), isNull);
    expect(parseCount(''), isNull);
  });

  test('receipt numbers', () {
    expect(receiptNumber(12, 45), '12-0045');
    expect(receiptNumber(1, 12345), '1-12345');
    expect({for (var i = 0; i < 1000; i++) newId()}, hasLength(1000));
  });
}

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:laffa_core/laffa_core.dart';

import '../l10n/words.dart';

export '../l10n/words.dart';

extension WordsOf on BuildContext {
  Words get w => Words.of(this);
}

extension Said on Words {
  /// 2 cartons + 5 pieces, out of pieces.
  String amountOf(int count, int perCarton) {
    if (perCarton == 1 || count.abs() < perCarton) return pieces(count);
    final rest = count.remainder(perCarton);
    return [cartons(count ~/ perCarton), if (rest != 0) pieces(rest)].join(' + ');
  }

  String lineAmount(Line line) =>
      [if (line.cartons > 0) cartons(line.cartons), if (line.pieces > 0) pieces(line.pieces)].join(' + ');

  /// -3 is "3 short", 2 is "2 over".
  String differenceOf(int count, int perCarton) => count == 0
      ? noDifference
      : count < 0
      ? short(amountOf(-count, perCarton))
      : over(amountOf(count, perCarton));

  // The digits stay 0-9 in Arabic too, the same as on the keypad and on the office's page
  String _date(String pattern, DateTime time) => latinDigits(DateFormat(pattern, localeName).format(time.toLocal()));

  String day(DateTime time) => _date('EEEE d MMMM', time);
  String time(DateTime time) => _date('h:mm a', time);
  String dayAndTime(DateTime time) => '${_date('d MMMM', time)}، ${this.time(time)}'.replaceAll('،', localeName == 'ar' ? '،' : ',');
  String fullDate(DateTime time) => '${_date('d/M/y', time)}  ${this.time(time)}';

  String kindOf(Doc doc) => switch (doc) {
    Sale() => receiptSale,
    GoodsReturn() => receiptReturn,
    Collection() => receiptCollection,
    DayClose() => receiptClose,
  };
}

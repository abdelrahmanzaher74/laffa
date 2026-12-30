import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/snapshot.dart';
import '../data/van_book.dart';
import '../state/sender.dart';
import 'home_screen.dart';
import 'keypad.dart';
import 'parts.dart';
import 'receipt_screen.dart';
import 'said.dart';
import 'theme.dart';

/// Counting the van and the cash. Every line has to be counted before the day can close.
class CountScreen extends StatefulWidget {
  const CountScreen(this.start, {super.key});

  final Snapshot start;

  @override
  State<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends State<CountScreen> {
  final _id = newId();
  final _good = <String, int>{};
  final _damaged = <String, int>{};
  int? _cash;
  var _busy = false;

  /// What the counting started from. When goods arrive meanwhile, what was counted is no longer true.
  late DayReport _seen = widget.start.today;
  var _changed = false;

  void _startAgainIfChanged(DayReport day) {
    if (_busy || day.stock == _seen.stock && day.expectedCash == _seen.expectedCash) return;
    _changed = _cash != null || _good.isNotEmpty || _damaged.isNotEmpty;
    _seen = day;
    _cash = null;
    _good.clear();
    _damaged.clear();
  }

  int _toCount(DayReport day) =>
      (_cash == null ? 1 : 0) +
      day.lines.where((l) => !_good.containsKey(l.productId)).length +
      day.lines.where((l) => l.damaged != 0 && !_damaged.containsKey(l.productId)).length;

  Future<void> _close(DayReport day) async {
    final w = context.w;
    final wrong =
        (_cash == day.expectedCash ? 0 : 1) +
        day.lines.where((l) => _good[l.productId] != l.expected).length +
        day.lines.where((l) => l.damaged != 0 && _damaged[l.productId] != l.damaged).length;
    final sure = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Tint.sheet,
      shape: const RoundedRectangleBorder(),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(w.closeQuestion, style: const TextStyle(fontFamily: signFont, fontSize: 25)),
              const SizedBox(height: 6),
              if (wrong == 0) Text(w.closeAllMatch) else Warning(w.closeDifferences(wrong)),
              const SizedBox(height: 16),
              BigButton(w.closeNow, onTap: () => Navigator.pop(context, true)),
              const SizedBox(height: 10),
              BigButton(w.back, tone: Tone.white, onTap: () => Navigator.pop(context, false)),
            ],
          ),
        ),
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final sender = context.read<Sender>();
    try {
      final doc = await context.read<VanBook>().closeDay(
        id: _id,
        seen: day,
        counted: _good,
        countedDamaged: _damaged,
        countedCash: _cash!,
      );
      sender.nudge();
      if (mounted) showNewReceipt(context, doc);
    } on NotSavedException {
      if (!mounted) return;
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) {
      final w = context.w, day = now.today;
      _startAgainIfChanged(day);
      final left = _toCount(day);
      return LaffaPage(
        title: w.countTitle,
        subtitle: left == 0 ? null : Text(w.toCount(left)),
        bottom: BigButton(left == 0 ? w.closeNow : w.toCount(left), onTap: left > 0 || _busy ? null : () => _close(day)),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (_changed) Warning(w.dayChanged),
            _CashCount(
              expected: day.expectedCash,
              counted: _cash,
              onCount: (cash) => setState(() => _cash = cash),
            ),
            for (final l in day.lines) ...[
              _GoodsCount(
                name: l.name,
                expected: l.expected,
                perCarton: l.perCarton,
                counted: _good[l.productId],
                onCount: (n) => setState(() => _good[l.productId] = n),
              ),
              if (l.damaged != 0)
                _GoodsCount(
                  name: '${l.name} (${w.damaged})',
                  expected: l.damaged,
                  perCarton: l.perCarton,
                  counted: _damaged[l.productId],
                  onCount: (n) => setState(() => _damaged[l.productId] = n),
                ),
            ],
          ],
        ),
      );
    },
  );
}

class _CashCount extends StatelessWidget {
  const _CashCount({required this.expected, required this.counted, required this.onCount});

  final int expected;
  final int? counted;
  final ValueChanged<int> onCount;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    return _Frame(
      name: w.cashInHand,
      done: counted != null,
      expected: Row(
        children: [
          Text('${w.shouldBe}: ', style: const TextStyle(color: Tint.soft)),
          Flexible(child: MoneyText(expected, size: 16)),
        ],
      ),
      result: counted == null
          ? null
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                MoneyText(counted!, size: 20),
                if (counted == expected)
                  Text(w.noDifference, style: const TextStyle(color: Tint.green, fontWeight: FontWeight.w600))
                else ...[
                  Text('${w.difference}:', style: const TextStyle(color: Tint.serial, fontWeight: FontWeight.w600)),
                  MoneyText(counted! - expected, color: Tint.serial),
                ],
              ],
            ),
      onMatch: () => onCount(expected),
      onType: () async {
        final typed = await askMoney(context, title: w.countCash);
        if (typed != null) onCount(typed);
      },
    );
  }
}

class _GoodsCount extends StatelessWidget {
  const _GoodsCount({
    required this.name,
    required this.expected,
    required this.perCarton,
    required this.counted,
    required this.onCount,
  });

  final String name;
  final int expected, perCarton;
  final int? counted;
  final ValueChanged<int> onCount;

  @override
  Widget build(BuildContext context) {
    final w = context.w, counted = this.counted;
    return _Frame(
      name: name,
      done: counted != null,
      expected: Text('${w.shouldBe}: ${w.amountOf(expected, perCarton)}', style: const TextStyle(color: Tint.soft)),
      result: counted == null
          ? null
          : Text(
              counted == expected ? w.noDifference : '${w.amountOf(counted, perCarton)}: ${w.differenceOf(counted - expected, perCarton)}',
              style: TextStyle(fontWeight: FontWeight.w600, color: counted == expected ? Tint.green : Tint.serial),
            ),
      onMatch: expected < 0 ? null : () => onCount(expected),
      onType: () async {
        var cartons = 0;
        if (perCarton > 1) {
          final typed = await askCount(context, title: '$name: ${w.howMany(w.carton)}', most: 100000);
          if (typed == null || !context.mounted) return;
          cartons = typed;
        }
        final pieces = await askCount(context, title: '$name: ${w.howMany(w.piece)}', most: 100000);
        if (pieces != null) onCount(cartons * perCarton + pieces);
      },
    );
  }
}

/// One thing to count: a tap when it matches, the keypad when it does not.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.name,
    required this.done,
    required this.expected,
    required this.result,
    required this.onMatch,
    required this.onType,
  });

  final String name;
  final bool done;
  final Widget expected;
  final Widget? result;
  final VoidCallback? onMatch;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    return Container(
      decoration: BoxDecoration(
        color: done ? const Color(0xFFF3F5FC) : Tint.sheet,
        border: const Border(bottom: BorderSide(color: Tint.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
              if (done) const Icon(Icons.check_sharp, color: Tint.carbon),
            ],
          ),
          expected,
          ?result,
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: BigButton(w.matches, small: true, tone: done ? Tone.white : Tone.carbon, onTap: onMatch),
              ),
              const SizedBox(width: 10),
              Expanded(child: BigButton(w.typeCount, small: true, tone: Tone.white, onTap: onType)),
            ],
          ),
        ],
      ),
    );
  }
}

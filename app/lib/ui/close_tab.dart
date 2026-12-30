import 'package:flutter/material.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/snapshot.dart';
import 'count_screen.dart';
import 'parts.dart';
import 'said.dart';
import 'theme.dart';

/// The end of the day: what should be in the van and in the pocket, before counting.
class CloseTab extends StatelessWidget {
  const CloseTab(this.now, {super.key});

  final Snapshot now;

  @override
  Widget build(BuildContext context) {
    final w = context.w, today = now.today;
    final empty = today.lines.isEmpty && today.expectedCash == 0 && now.entries.every((e) => !e.today);
    return LaffaPage(
      title: w.closeTitle,
      canGoBack: false,
      subtitle: Text(w.openSince(w.dayAndTime(now.openedAt))),
      bottom: BigButton(
        w.startCount,
        onTap: empty ? null : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CountScreen(now))),
      ),
      child: empty
          ? Nothing(w.nothingToClose)
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Paper(
                    child: Column(
                      children: [
                        if (today.openingCash != 0) SumRow(w.openingCash, today.openingCash),
                        SumRow(w.cashSales, today.cashSales),
                        const Divider(),
                        SumRow(w.collections, today.collected),
                        if (today.refunded > 0) ...[const Divider(), SumRow(w.refunds, -today.refunded)],
                        const Divider(color: Tint.carbon, thickness: 2, height: 2),
                        SumRow(w.cashExpected, today.expectedCash, strong: true),
                      ],
                    ),
                  ),
                ),
                SectionTitle(w.goodsExpected),
                for (final line in today.lines) _Line(line),
              ],
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final CountLine line;

  @override
  Widget build(BuildContext context) {
    final w = context.w, l = line;
    String of(int n) => w.amountOf(n, l.perCarton);
    return Container(
      decoration: const BoxDecoration(
        color: Tint.sheet,
        border: Border(bottom: BorderSide(color: Tint.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          Text(
            [
              if (l.opening != 0) '${w.opening}: ${of(l.opening)}',
              if (l.loaded != 0) '${w.loaded}: ${of(l.loaded)}',
              if (l.sold != 0) '${w.sold}: ${of(l.sold)}',
              if (l.returned != 0) '${w.returned}: ${of(l.returned)}',
              if (l.damaged != 0) '${w.damaged}: ${of(l.damaged)}',
            ].join('  ·  '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text('${w.shouldBe}: ${of(l.expected)}', style: const TextStyle(fontWeight: FontWeight.w600, color: Tint.carbon)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/snapshot.dart';
import 'parts.dart';
import 'said.dart';
import 'theme.dart';

/// What is in the van right now.
class VanTab extends StatelessWidget {
  const VanTab(this.now, {super.key});

  final Snapshot now;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final inVan = now.today.lines.where((l) => l.expected != 0).toList();
    final damaged = now.today.lines.where((l) => l.damaged != 0).toList();
    return LaffaPage(
      title: w.vanTitle,
      canGoBack: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (inVan.isEmpty) Nothing(now.today.lines.isEmpty ? w.emptyVan : w.vanEmpty),
          for (final l in inVan)
            _Goods(
              l.name,
              pieces: l.expected,
              perCarton: l.perCarton,
              detail: [
                if (l.loaded != 0) '${w.loadedToday}: ${w.amountOf(l.loaded, l.perCarton)}',
                if (l.sold != 0) '${w.sold}: ${w.amountOf(l.sold, l.perCarton)}',
                if (l.returned != 0) '${w.returned}: ${w.amountOf(l.returned, l.perCarton)}',
              ].join('\n'),
            ),
          if (damaged.isNotEmpty) ...[
            SectionTitle(w.damagedInVan),
            for (final l in damaged) _Goods(l.name, pieces: l.damaged, perCarton: l.perCarton),
          ],
        ],
      ),
    );
  }
}

class _Goods extends StatelessWidget {
  const _Goods(this.name, {required this.pieces, required this.perCarton, this.detail = ''});

  final String name;
  final int pieces, perCarton;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final cartons = perCarton == 1 ? 0 : pieces ~/ perCarton, single = pieces - cartons * perCarton;
    return Container(
      decoration: const BoxDecoration(
        color: Tint.sheet,
        border: Border(bottom: BorderSide(color: Tint.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                if (detail.isNotEmpty) Text(detail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: w.amountOf(pieces, perCarton),
            excludeSemantics: true,
            child: Row(
              children: [
                if (cartons != 0) _Count(cartons, w.carton),
                if (cartons != 0 && single != 0) const SizedBox(width: 14),
                if (single != 0) _Count(single, w.piece),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count, this.unit);

  final int count;
  final String unit;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$count',
        textDirection: TextDirection.ltr,
        style: TextStyle(fontSize: 26, height: 1.1, fontWeight: FontWeight.w700, color: count < 0 ? Tint.serial : Tint.text),
      ),
      Text(unit, style: const TextStyle(fontSize: 13, color: Tint.soft)),
    ],
  );
}

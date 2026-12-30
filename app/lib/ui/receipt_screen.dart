import 'dart:io';

import 'package:flutter/material.dart';
import 'package:laffa_core/laffa_core.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/snapshot.dart';
import 'home_screen.dart';
import 'parts.dart';
import 'receipt.dart';
import 'said.dart';
import 'theme.dart';

/// After saving: back to the route, with the new receipt on top.
void showNewReceipt(BuildContext context, Doc doc) => Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute<void>(builder: (_) => ReceiptScreen(doc)),
  (route) => route.isFirst,
);

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen(this.doc, {super.key});

  final Doc doc;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  var _busy = false;

  Future<void> _share(Snapshot now) async {
    setState(() => _busy = true);
    // Marked as left to right. In an Arabic line the number would turn around otherwise
    final number = '\u2066${widget.doc.number}\u2069';
    final text = context.w.shareText(context.w.kindOf(widget.doc), number, now.company.name);
    try {
      final picture = await receiptPicture(context, _sheet(now));
      final file = File('${(await getTemporaryDirectory()).path}/laffa-${widget.doc.number}.png');
      await file.writeAsBytes(picture, flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'image/png')], text: text));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  ReceiptSheet _sheet(Snapshot now) => ReceiptSheet(doc: widget.doc, company: now.company, repName: now.rep.name);

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) {
      final w = context.w, doc = widget.doc;
      final delivery = now.entries.where((e) => e.doc.id == doc.id).firstOrNull?.delivery ?? Delivery.arrived;
      return LaffaPage(
        title: w.kindOf(doc),
        subtitle: Text(switch (delivery) {
          Delivery.waiting => '${w.saved}. ${w.waitingMark}',
          Delivery.refused => w.refusedMark,
          Delivery.arrived => w.arrivedMark,
        }),
        bottom: Row(
          children: [
            Expanded(
              flex: 3,
              child: BigButton(
                doc is DayClose ? w.shareReport : w.share,
                icon: Icons.share_sharp,
                onTap: _busy ? null : () => _share(now),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: BigButton(w.done, tone: Tone.white, onTap: () => Navigator.pop(context))),
          ],
        ),
        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 28), child: _Stacked(delivery, _sheet(now))),
      );
    },
  );
}

/// The white sheet, with the pink copy showing under it until the office has it.
class _Stacked extends StatelessWidget {
  const _Stacked(this.delivery, this.sheet);

  final Delivery delivery;
  final Widget sheet;

  @override
  Widget build(BuildContext context) => delivery == Delivery.arrived
      ? sheet
      : Stack(
          children: [
            PositionedDirectional(
              start: 0,
              end: 0,
              top: 10,
              bottom: 0,
              child: Transform.rotate(angle: .012, child: const ColoredBox(color: Tint.pink)),
            ),
            Padding(padding: const EdgeInsets.only(bottom: 6), child: sheet),
          ],
        );
}

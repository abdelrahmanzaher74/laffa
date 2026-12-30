import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:laffa_core/laffa_core.dart';

import 'parts.dart';
import 'said.dart';
import 'theme.dart';

/// One sheet of the receipt book, the same on the screen and in the picture that is sent.
class ReceiptSheet extends StatelessWidget {
  const ReceiptSheet({super.key, required this.doc, required this.company, required this.repName});

  final Doc doc;
  final Company company;
  final String repName;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final doc = this.doc;
    return ClipPath(
      clipper: const _TornEdge(),
      child: Container(
        color: Tint.sheet,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              company.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: signFont, fontSize: 24, height: 1.25, color: Tint.carbon),
            ),
            if (company.phone.isNotEmpty)
              Text(company.phone, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 10),
            Container(
              decoration: const BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Tint.carbon, width: 2))),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(w.kindOf(doc), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  Serial(doc.number, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _Fact(w.date, w.fullDate(doc.at)),
            if (_customer case final name?) _Fact(w.customer, name),
            _Fact(w.rep, repName),
            const SizedBox(height: 10),
            ...switch (doc) {
              Sale() => [
                _Goods(doc.lines),
                if (doc.discount > 0) ...[SumRow(w.subtotal, doc.subtotal), SumRow(w.discount, -doc.discount)],
                SumRow(w.total, doc.total, strong: true),
                const Divider(color: Tint.carbon),
                SumRow(w.paidCash, doc.paid),
                if (doc.balanceChange > 0) SumRow(w.restOnAccount, doc.balanceChange),
                _Balance(doc.balanceAfter),
              ],
              GoodsReturn() => [
                _Goods(doc.lines),
                if (doc.deduction > 0) ...[SumRow(w.subtotal, doc.subtotal), SumRow(w.deduction, -doc.deduction)],
                SumRow(w.returnValue, doc.total, strong: true),
                const Divider(color: Tint.carbon),
                if (doc.refunded > 0) SumRow(w.refunded, doc.refunded),
                if (doc.balanceChange < 0) SumRow(w.offBalance, -doc.balanceChange),
                _Balance(doc.balanceAfter),
              ],
              Collection() => [
                Text(w.receivedFrom(doc.customerName), style: const TextStyle(fontSize: 17)),
                const SizedBox(height: 6),
                Center(child: MoneyText(doc.amount, size: 38)),
                const SizedBox(height: 10),
                _Balance(doc.balanceAfter),
              ],
              DayClose() => _closing(w, doc),
            },
            if (doc is! DayClose) ...[
              const SizedBox(height: 14),
              Text(w.notTax, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ],
        ),
      ),
    );
  }

  String? get _customer => switch (doc) {
    Sale(:final customerName) => customerName,
    GoodsReturn(:final customerName) => customerName,
    Collection(:final customerName) => customerName,
    DayClose() => null,
  };

  List<Widget> _closing(Words w, DayClose doc) => [
    if (doc.openingCash != 0) SumRow(w.openingCash, doc.openingCash),
    SumRow(w.cashSales, doc.cashSales),
    SumRow(w.collections, doc.collected),
    if (doc.refunded > 0) SumRow(w.refunds, -doc.refunded),
    SumRow(w.cashExpected, doc.expectedCash),
    SumRow(w.cashInHand, doc.countedCash, strong: true),
    if (doc.cashDifference != 0) SumRow(w.difference, doc.cashDifference, color: Tint.serial),
    const Divider(color: Tint.carbon, height: 12),
    for (final l in doc.lines)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${w.shouldBe}: ${w.amountOf(l.expected, l.perCarton)}', style: const TextStyle(fontSize: 14)),
            Text(
              '${w.counted}: ${w.amountOf(l.counted, l.perCarton)}'
              '${l.difference == 0 ? '' : '  (${w.differenceOf(l.difference, l.perCarton)})'}',
              style: TextStyle(fontSize: 14, color: l.difference == 0 ? Tint.text : Tint.serial),
            ),
            if (l.damaged != 0 || l.countedDamaged != 0)
              Text(
                '${w.damaged}: ${w.amountOf(l.countedDamaged, l.perCarton)}'
                '${l.damagedDifference == 0 ? '' : '  (${w.differenceOf(l.damagedDifference, l.perCarton)})'}',
                style: TextStyle(fontSize: 14, color: l.damagedDifference == 0 ? Tint.text : Tint.serial),
              ),
          ],
        ),
      ),
  ];
}

class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value);

  final String name, value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 1),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$name: ', style: const TextStyle(color: Tint.soft)),
          TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
      style: const TextStyle(fontSize: 15, height: 1.35),
    ),
  );
}

class _Balance extends StatelessWidget {
  const _Balance(this.balance);

  final int balance;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(border: Border.all(color: Tint.carbon, width: 1.5)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    child: SumRow(context.w.balanceAfter, balance),
  );
}

/// Item, quantity and amount between ruled lines, as on the printed form.
class _Goods extends StatelessWidget {
  const _Goods(this.lines);

  final List<Line> lines;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    String named(Line line) => line.damaged ? '${line.name} (${w.damaged})' : line.name;
    if (bigLetters(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines) ...[
            const Divider(),
            const SizedBox(height: 6),
            Text(named(line), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            Text(w.lineAmount(line), style: const TextStyle(fontSize: 14)),
            Align(alignment: AlignmentDirectional.centerEnd, child: MoneyText(line.total, size: 15)),
            const SizedBox(height: 6),
          ],
          const Divider(color: Tint.carbon),
        ],
      );
    }
    const head = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Tint.carbon);
    Widget cell(Widget child, {bool money = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Align(alignment: money ? Alignment.centerRight : AlignmentDirectional.centerStart, child: child),
    );
    return Table(
      columnWidths: const {0: FlexColumnWidth(1.35), 1: FlexColumnWidth(), 2: FlexColumnWidth(.95)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: Tint.line),
        verticalInside: BorderSide(color: Tint.line),
        bottom: BorderSide(color: Tint.carbon, width: 1.5),
      ),
      children: [
        TableRow(
          children: [
            cell(Text(w.item, style: head)),
            cell(Text(w.quantity, style: head)),
            cell(Text(w.total, style: head), money: true),
          ],
        ),
        for (final line in lines)
          TableRow(
            children: [
              cell(
                Text(
                  named(line),
                  style: const TextStyle(fontSize: 15, height: 1.25),
                ),
              ),
              cell(Text(w.lineAmount(line), style: const TextStyle(fontSize: 14, height: 1.25))),
              cell(MoneyText(line.total, size: 15), money: true),
            ],
          ),
      ],
    );
  }
}

/// The bottom edge, torn out of the book.
class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) {
    const tooth = 7.0;
    final teeth = (size.width / (tooth * 2)).round();
    final step = size.width / teeth;
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth);
    for (var i = 0; i < teeth; i++) {
      final right = size.width - i * step;
      path
        ..lineTo(right - step / 2, size.height)
        ..lineTo(right - step, size.height - tooth);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}

/// Draws a receipt as a PNG, always the same size, whatever the phone's screen or font size is.
///
/// Flutter lays the text out here exactly as on the screen, so Arabic letters join
/// and run from right to left without a separate PDF engine to get wrong.
Future<Uint8List> receiptPicture(BuildContext context, ReceiptSheet sheet) async {
  const width = 400.0, sharpness = 2.7;
  final boundary = RenderRepaintBoundary();
  final view = RenderView(
    view: View.of(context),
    configuration: const ViewConfiguration(
      logicalConstraints: BoxConstraints(minWidth: width, maxWidth: width),
      physicalConstraints: BoxConstraints(minWidth: width * sharpness, maxWidth: width * sharpness),
      devicePixelRatio: sharpness,
    ),
    child: boundary,
  );
  final pipeline = PipelineOwner()..rootNode = view;
  view.prepareInitialFrame();
  final owner = BuildOwner(focusManager: FocusManager());
  final locale = Localizations.localeOf(context);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(width, 4000)),
      child: Localizations(
        locale: locale,
        delegates: Words.localizationsDelegates,
        child: Theme(
          data: Theme.of(context),
          child: Directionality(
            textDirection: Directionality.of(context),
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Tint.text, fontFamily: 'Rubik'),
              child: ColoredBox(
                color: Tint.desk,
                child: Padding(padding: const EdgeInsets.all(10), child: sheet),
              ),
            ),
          ),
        ),
      ),
    ),
  ).attachToRenderTree(owner);
  // The texts are ready one turn later, because they come from a future
  await Future<void>.delayed(Duration.zero);
  owner
    ..buildScope(root)
    ..finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  final image = await boundary.toImage(pixelRatio: sharpness);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

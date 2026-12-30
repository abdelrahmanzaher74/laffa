import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/office_link.dart';
import '../data/snapshot.dart';
import '../data/van_book.dart';
import '../state/sender.dart';
import 'parts.dart';
import 'receipt_screen.dart';
import 'said.dart';
import 'theme.dart';

/// Every receipt this phone wrote, and what is still waiting for the office.
class BookTab extends StatelessWidget {
  const BookTab(this.now, {super.key});

  final Snapshot now;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final today = now.entries.where((e) => e.today).toList();
    final before = now.entries.where((e) => !e.today).toList();
    return LaffaPage(
      title: w.bookTitle,
      canGoBack: false,
      subtitle: Text(w.bookNumber(now.book)),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: 3 + today.length + before.length,
        itemBuilder: (context, i) {
          if (i == 0) return _Outbox(now);
          if (i == 1) {
            return now.entries.isEmpty
                ? Nothing(w.noReceipts)
                : today.isEmpty
                ? const SizedBox()
                : SectionTitle(w.sinceClose);
          }
          if (i < 2 + today.length) return EntryRow(today[i - 2]);
          if (i == 2 + today.length) return before.isEmpty ? const SizedBox() : SectionTitle(w.before);
          return EntryRow(before[i - 3 - today.length]);
        },
      ),
    );
  }
}

class _Outbox extends StatelessWidget {
  const _Outbox(this.now);

  final Snapshot now;

  @override
  Widget build(BuildContext context) => BlocBuilder<Sender, SendState>(
    builder: (context, send) {
      final w = context.w, sender = context.read<Sender>(), book = context.read<VanBook>();
      final unsent = now.unsent > 0;
      return Paper(
        color: unsent ? Tint.pink : Tint.sheet,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              unsent ? w.unsent(now.unsent) : (now.entries.isEmpty ? w.nothingYet : w.allArrived),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: unsent ? Tint.plum : Tint.text),
            ),
            const SizedBox(height: 4),
            Text(now.lastSent == null ? w.neverSent : w.lastSent(w.dayAndTime(now.lastSent!))),
            if (now.waiting > 0) Text(w.willSend),
            if (send.problem != null && !(now.demo && !now.practiceNetwork)) ...[
              const SizedBox(height: 10),
              Warning(problemOf(w, send.problem!)),
            ],
            if (now.refused > 0) ...[
              const SizedBox(height: 10),
              Warning(w.refusedNote),
              const SizedBox(height: 10),
              BigButton(
                w.tryAgain,
                small: true,
                tone: Tone.white,
                onTap: () async {
                  await book.retryRefused();
                  await sender.send();
                },
              ),
            ],
            if (now.demo) ...[
              const SizedBox(height: 12),
              MergeSemantics(
                child: Material(
                  color: Tint.sheet,
                  child: SwitchListTile(
                    value: now.practiceNetwork,
                    activeTrackColor: Tint.carbon,
                    title: Text(w.practiceNetwork, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(now.practiceNetwork ? w.practiceOn : w.practiceOff),
                    onChanged: (on) async {
                      await book.saveSetting('practice_network', on ? 'on' : 'off');
                      await sender.send();
                    },
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              BigButton(send.busy ? w.sending : w.sendNow, small: true, onTap: send.busy ? null : sender.send),
            ],
          ],
        ),
      );
    },
  );

  static String problemOf(Words w, LinkProblem problem) => switch (problem) {
    LinkProblem.noConnection => w.problemNoConnection,
    LinkProblem.signedOut => w.problemSignedOut,
    _ => w.problemTrouble,
  };
}

/// One receipt in a list. Pink while it is only on this phone.
class EntryRow extends StatelessWidget {
  const EntryRow(this.entry, {super.key});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final w = context.w, doc = entry.doc;
    final waiting = entry.delivery != Delivery.arrived;
    final name = switch (doc) {
      Sale(:final customerName) => customerName,
      GoodsReturn(:final customerName) => customerName,
      Collection(:final customerName) => customerName,
      DayClose(:final matches) => matches ? w.noDifference : w.difference,
    };
    final amount = MoneyText(doc.total, size: 19);
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Serial(doc.number, size: 17),
            Text(w.kindOf(doc), style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        Text(name),
        Text(
          entry.delivery == Delivery.arrived
              ? w.dayAndTime(doc.at)
              : '${w.dayAndTime(doc.at)}  ·  ${entry.delivery == Delivery.waiting ? w.waitingMark : w.refusedMark}',
          style: TextStyle(fontSize: 14, color: waiting ? Tint.plum : Tint.soft),
        ),
      ],
    );
    return Material(
      color: waiting ? Tint.pink : Tint.sheet,
      shape: const Border(bottom: BorderSide(color: Tint.line)),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReceiptScreen(doc))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: bigLetters(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [about, Align(alignment: AlignmentDirectional.centerEnd, child: amount)],
                )
              : Row(
                  children: [Expanded(child: about), const SizedBox(width: 12), MoneyColumn(child: amount)],
                ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/van_book.dart';
import '../state/sender.dart';
import 'home_screen.dart';
import 'keypad.dart';
import 'parts.dart';
import 'receipt_screen.dart';
import 'said.dart';
import 'theme.dart';

void openCollection(BuildContext context, String customerId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CollectScreen(customerId)));

class CollectScreen extends StatefulWidget {
  const CollectScreen(this.customerId, {super.key});

  final String customerId;

  @override
  State<CollectScreen> createState() => _CollectScreenState();
}

class _CollectScreenState extends State<CollectScreen> {
  final _id = newId();
  int? _amount;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    // The keypad is what the rep came for
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  Future<void> _ask() async {
    final customer = (await context.read<VanBook>().read())?.customer(widget.customerId);
    if (!mounted || customer == null) return;
    final w = context.w;
    final typed = await askMoney(
      context,
      title: w.collectTitle(customer.name),
      quick: [if (customer.balance > 0) ('${w.wholeBalance}: ${formatPounds(customer.balance)}', customer.balance)],
    );
    if (typed != null && mounted) setState(() => _amount = typed);
  }

  Future<void> _save(int amount) async {
    setState(() => _busy = true);
    final sender = context.read<Sender>(), w = context.w;
    try {
      final doc = await context.read<VanBook>().collect(id: _id, customerId: widget.customerId, amount: amount);
      sender.nudge();
      if (mounted) showNewReceipt(context, doc);
    } on NotSavedException {
      if (!mounted) return;
      setState(() => _busy = false);
      say(context, w.notSavedRules);
    }
  }

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) {
      final w = context.w, amount = _amount ?? 0;
      final customer = now.customer(widget.customerId);
      if (customer == null) return LaffaPage(title: w.collect, child: Nothing(w.nothingFound));
      final after = customer.balance - amount;
      return LaffaPage(
        title: w.collectTitle(customer.name),
        bottom: BigButton(w.saveCollection, onTap: _busy || amount == 0 ? null : () => _save(amount)),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Paper(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(w.amount, style: const TextStyle(color: Tint.soft)),
                  const SizedBox(height: 4),
                  Semantics(
                    container: true,
                    button: true,
                    child: InkWell(
                      onTap: _ask,
                      child: Container(
                        decoration: BoxDecoration(border: Border.all(color: Tint.carbon, width: 2), borderRadius: corner),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(child: Align(child: MoneyText(amount, size: 40, color: amount == 0 ? Tint.line : Tint.text))),
                            const Icon(Icons.edit_sharp, color: Tint.carbon),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SumRow(customer.balance < 0 ? w.inCredit : w.owes, customer.balance.abs()),
                  const Divider(),
                  SumRow(w.balanceAfter, after, strong: true),
                ],
              ),
            ),
            if (amount > 0 && after < 0) ...[
              const SizedBox(height: 12),
              Warning(w.moreThanOwed(formatPounds(-after))),
            ],
          ],
        ),
      );
    },
  );
}

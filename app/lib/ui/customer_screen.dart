import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'book_tab.dart';
import 'collect_screen.dart';
import 'home_screen.dart';
import 'parts.dart';
import 'said.dart';
import 'sell_screen.dart';
import 'theme.dart';

class CustomerScreen extends StatelessWidget {
  const CustomerScreen(this.customerId, {super.key});

  final String customerId;

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) {
      final w = context.w;
      final customer = now.customer(customerId);
      if (customer == null) return LaffaPage(title: '', child: Nothing(w.nothingFound));
      final entries = now.entries.where((e) => e.doc.customerId == customerId).toList();
      return LaffaPage(
        title: customer.name,
        subtitle: customer.address.isEmpty ? null : Text(customer.address),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigButton(w.sell, icon: Icons.receipt_sharp, onTap: () => openSale(context, customerId)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: BigButton(w.collect, tone: Tone.white, onTap: () => openCollection(context, customerId))),
                const SizedBox(width: 10),
                Expanded(child: BigButton(w.takeBack, tone: Tone.white, onTap: () => openReturn(context, customerId))),
              ],
            ),
          ],
        ),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Paper(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.balance == 0
                        ? w.owesNothing
                        : customer.balance > 0
                        ? w.owes
                        : w.inCredit,
                    style: const TextStyle(color: Tint.soft),
                  ),
                  if (customer.balance != 0) MoneyText(customer.balance.abs(), size: 36),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('${w.creditLimit}: ', style: const TextStyle(color: Tint.soft)),
                      switch (customer.creditLimit) {
                        null => Text(w.noLimit),
                        0 => Text(w.cashOnly),
                        final limit => MoneyText(limit, size: 16),
                      },
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (customer.address.isNotEmpty)
                        Expanded(
                          child: BigButton(
                            w.map,
                            icon: Icons.place_sharp,
                            tone: Tone.white,
                            small: true,
                            onTap: () => _open(context, Uri(scheme: 'geo', path: '0,0', queryParameters: {'q': customer.address})),
                          ),
                        ),
                      if (customer.address.isNotEmpty && customer.phone.isNotEmpty) const SizedBox(width: 10),
                      if (customer.phone.isNotEmpty)
                        Expanded(
                          child: BigButton(
                            w.call,
                            icon: Icons.call_sharp,
                            tone: Tone.white,
                            small: true,
                            onTap: () => _open(context, Uri(scheme: 'tel', path: customer.phone)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SectionTitle(w.receiptsHere),
            if (entries.isEmpty) Nothing(w.noReceipts) else for (final entry in entries) EntryRow(entry),
          ],
        ),
      );
    },
  );

  Future<void> _open(BuildContext context, Uri uri) async {
    final noApp = context.w.noApp;
    // Uri writes spaces as +, which map apps would show as they are
    final opened = await launchUrl(Uri.parse('$uri'.replaceAll('+', '%20'))).catchError((_) => false);
    if (!opened && context.mounted) say(context, noApp);
  }
}


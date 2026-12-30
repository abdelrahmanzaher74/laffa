import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/van_book.dart';
import '../state/cart_cubit.dart';
import '../state/sender.dart';
import 'home_screen.dart';
import 'keypad.dart';
import 'parts.dart';
import 'receipt_screen.dart';
import 'said.dart';
import 'theme.dart';

void openCheckout(BuildContext context, String customerId, {required bool takingBack}) {
  final cart = context.read<CartCubit>();
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(value: cart, child: CheckoutScreen(customerId, takingBack: takingBack)),
    ),
  );
}

/// The last look before saving: the goods, the discount, and how it is paid.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen(this.customerId, {super.key, required this.takingBack});

  final String customerId;
  final bool takingBack;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  var _busy = false;

  Future<void> _save(CartCubit cart) async {
    setState(() => _busy = true);
    final book = context.read<VanBook>(), sender = context.read<Sender>(), w = context.w;
    final picked = cart.state;
    try {
      final doc = widget.takingBack
          ? await book.takeBack(
              id: cart.id,
              customerId: widget.customerId,
              lines: picked.all,
              deduction: picked.discount,
              refunded: picked.cash,
            )
          : await book.sell(
              id: cart.id,
              customerId: widget.customerId,
              lines: picked.all,
              discount: picked.discount,
              paid: picked.cash,
            );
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
    builder: (context, now) => BlocBuilder<CartCubit, CartState>(
      builder: (context, picked) {
        final w = context.w, cart = context.read<CartCubit>(), back = widget.takingBack;
        final customer = now.customer(widget.customerId);
        if (customer == null) return LaffaPage(title: w.checkout, child: Nothing(w.nothingFound));
        final sale = SaleCheck(
          lines: picked.all,
          van: now.van,
          discount: picked.discount,
          discountLimit: now.rep.discountLimit,
          paid: picked.cash,
          balance: customer.balance,
          creditLimit: customer.creditLimit,
        );
        final taken = ReturnCheck(
          lines: picked.all,
          deduction: picked.discount,
          refunded: picked.cash,
          balance: customer.balance,
          cashInHand: now.cashInHand,
        );
        final mayDiscount = back ? picked.subtotal : sale.discountAllowed;

        Future<void> askDiscount() async {
          final typed = await askMoney(
            context,
            title: back ? w.deduction : w.discount,
            most: mayDiscount,
            mostText: back ? null : (most) => w.discountMost(formatPounds(most)),
            quick: [
              if (picked.discount > 0) (w.noDiscount, 0),
              if (!back && mayDiscount > 0) (formatPounds(mayDiscount), mayDiscount),
            ],
          );
          if (typed != null) cart.discount(typed);
        }

        Future<void> choose(Pay pay) async {
          if (pay != Pay.part) return cart.pay(pay);
          final typed = await askMoney(context, title: back ? w.refunded : w.paidCash, most: picked.total);
          if (typed != null) cart.pay(Pay.part, part: typed);
        }

        final warned = !back && sale.overCredit > 0;
        return LaffaPage(
          title: w.checkout,
          subtitle: Text(customer.name),
          bottom: BigButton(
            warned ? w.saveAnyway : w.save,
            onTap: _busy || !(back ? taken.allowed : sale.allowed) ? null : () => _save(cart),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              Paper(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    for (final line in picked.all) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(line.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(
                                    line.damaged ? '${w.lineAmount(line)} · ${w.damaged}' : w.lineAmount(line),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            MoneyColumn(child: MoneyText(line.total)),
                          ],
                        ),
                      ),
                      const Divider(),
                    ],
                    SumRow(w.subtotal, picked.subtotal),
                    const Divider(),
                    InkWell(
                      onTap: mayDiscount > 0 || picked.discount > 0 ? askDiscount : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                back ? w.deduction : w.discount,
                                style: mayDiscount > 0
                                    ? const TextStyle(color: Tint.carbon, fontWeight: FontWeight.w600)
                                    : const TextStyle(color: Tint.soft),
                              ),
                            ),
                            if (mayDiscount > 0) const Icon(Icons.edit_sharp, size: 18, color: Tint.carbon),
                            const SizedBox(width: 10),
                            picked.discount == 0
                                ? Text(w.noDiscount, style: const TextStyle(color: Tint.soft))
                                : MoneyColumn(child: MoneyText(-picked.discount)),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Tint.carbon, thickness: 2, height: 2),
                    SumRow(back ? w.returnValue : w.total, picked.total, strong: true),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(back ? w.refundHow : w.paidNow, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Choice(
                options: back
                    ? [(Pay.account, w.offBalance), (Pay.cash, w.refundCash), (Pay.part, w.refundPart)]
                    : [(Pay.cash, w.allCash), (Pay.account, w.allCredit), (Pay.part, w.partCash)],
                chosen: picked.pay,
                onChoose: choose,
              ),
              const SizedBox(height: 8),
              Paper(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: Column(
                  children: [
                    SumRow(back ? w.refunded : w.paidCash, picked.cash),
                    const Divider(),
                    SumRow(back ? w.offBalance : w.restOnAccount, picked.total - picked.cash),
                    const Divider(),
                    SumRow(w.balanceAfter, back ? taken.balanceAfter : sale.balanceAfter),
                  ],
                ),
              ),
              if (warned) ...[
                const SizedBox(height: 12),
                Warning(w.overCredit(formatPounds(sale.overCredit)), detail: w.overCreditHint),
              ],
              if (back && taken.notEnoughCash) ...[
                const SizedBox(height: 12),
                Warning(w.notEnoughCash(formatPounds(now.cashInHand))),
              ],
              if (!back && sale.short.isNotEmpty) ...[const SizedBox(height: 12), Warning(w.notSavedRules)],
            ],
          ),
        );
      },
    ),
  );
}

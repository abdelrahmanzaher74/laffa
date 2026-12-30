import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/snapshot.dart';
import '../state/cart_cubit.dart';
import 'checkout_screen.dart';
import 'home_screen.dart';
import 'keypad.dart';
import 'parts.dart';
import 'said.dart';
import 'theme.dart';

void openSale(BuildContext context, String customerId) => _open(context, PickScreen(customerId));

void openReturn(BuildContext context, String customerId) => _open(context, PickScreen(customerId, takingBack: true));

void _open(BuildContext context, PickScreen screen) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) => CartCubit(pay: screen.takingBack ? Pay.account : Pay.cash),
      child: screen,
    ),
  ),
);

/// Picking goods, for a sale or for a return. One tap adds one carton or one piece.
class PickScreen extends StatefulWidget {
  const PickScreen(this.customerId, {super.key, this.takingBack = false});

  final String customerId;
  final bool takingBack;

  @override
  State<PickScreen> createState() => _PickScreenState();
}

class _PickScreenState extends State<PickScreen> {
  var _byCarton = true;
  var _damaged = false;
  var _looking = '';

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) => BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        final w = context.w, back = widget.takingBack;
        final customer = now.customer(widget.customerId);
        final all = [
          for (final p in now.products)
            // Out of the van, only what is in it can be sold. Anything can come back
            if (back ? p.active : p.active && now.van.goodOf(p.id) > 0 || cart.piecesOf(p.id) > 0) p,
        ];
        final shown = all.where((p) => p.name.contains(_looking)).toList();
        return LaffaPage(
          title: back ? w.returnPageTitle(customer?.name ?? '') : w.sellPageTitle(customer?.name ?? ''),
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (back) ...[
                Choice(
                  options: [(false, '${w.good}\n${w.goodHint}'), (true, w.damaged)],
                  chosen: _damaged,
                  onChoose: (damaged) => setState(() => _damaged = damaged),
                ),
                const SizedBox(height: 8),
              ],
              Choice(
                options: [(true, w.carton), (false, w.piece)],
                chosen: _byCarton,
                onChoose: (byCarton) => setState(() => _byCarton = byCarton),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(back ? w.returnValue : w.total, style: const TextStyle(color: Tint.soft, height: 1.2)),
                        MoneyText(cart.subtotal, size: 26),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BigButton(
                      w.continueButton,
                      onTap: cart.lines.isEmpty ? null : () => openCheckout(context, widget.customerId, takingBack: back),
                    ),
                  ),
                ],
              ),
            ],
          ),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              if (all.length > 7)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    onChanged: (text) => setState(() => _looking = text.trim()),
                    decoration: InputDecoration(hintText: w.search, prefixIcon: const Icon(Icons.search_sharp)),
                  ),
                ),
              if (all.isEmpty) Nothing(w.emptyVan) else if (shown.isEmpty) Nothing(w.nothingFound),
              for (final product in shown)
                _ProductRow(product, now: now, cart: cart, byCarton: _byCarton && product.hasCartons, damaged: _damaged && back, takingBack: back),
            ],
          ),
        );
      },
    ),
  );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(
    this.product, {
    required this.now,
    required this.cart,
    required this.byCarton,
    required this.damaged,
    required this.takingBack,
  });

  final Product product;
  final Snapshot now;
  final CartState cart;
  final bool byCarton, damaged, takingBack;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final line = cart.lines[(productId: product.id, damaged: damaged)];
    final count = (byCarton ? line?.cartons : line?.pieces) ?? 0;
    final unit = byCarton ? product.perCarton : 1;
    final left = now.van.goodOf(product.id) - cart.piecesOf(product.id);
    final canAdd = takingBack || left >= unit;

    void put(int value) => byCarton
        ? context.read<CartCubit>().put(product, cartons: value, damaged: damaged)
        : context.read<CartCubit>().put(product, pieces: value, damaged: damaged);

    Future<void> type() async {
      final most = takingBack ? null : count + left ~/ unit;
      final typed = await askCount(
        context,
        title: '${product.name}: ${w.howMany(byCarton ? w.carton : w.piece)}',
        most: most,
        mostText: most == null ? null : (most) => w.atMost(byCarton ? w.cartons(most) : w.pieces(most)),
      );
      if (typed != null && context.mounted) put(typed);
    }

    final picked = [
      for (final other in cart.lines.entries)
        if (other.key.productId == product.id)
          other.key.damaged ? '${w.lineAmount(other.value)} ${w.damaged}' : w.lineAmount(other.value),
    ];
    return Container(
      decoration: BoxDecoration(
        color: picked.isEmpty ? Tint.sheet : const Color(0xFFF3F5FC),
        border: const Border(bottom: BorderSide(color: Tint.line)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600)),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    MoneyText(byCarton ? product.cartonPrice : product.piecePrice, size: 16, weight: FontWeight.w500),
                    Text(byCarton ? w.perCarton(product.perCarton) : w.piece, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                if (picked.isNotEmpty)
                  Text(picked.join('  ·  '), style: const TextStyle(fontWeight: FontWeight.w600, color: Tint.carbon))
                else if (!takingBack)
                  Text(w.left(w.amountOf(left, product.perCarton)), style: Theme.of(context).textTheme.bodySmall),
                if (picked.isNotEmpty && !canAdd) Text(w.noneLeft, style: const TextStyle(fontSize: 14, color: Tint.serial)),
              ],
            ),
          ),
          if (count > 0) ...[
            _Step(Icons.remove_sharp, label: w.remove(product.name), onTap: () => put(count - 1)),
            InkWell(
              onTap: type,
              child: Container(
                constraints: const BoxConstraints(minWidth: 46, minHeight: 50, maxWidth: 80),
                alignment: Alignment.center,
                child: FittedBox(
                  child: Text('$count', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
          _Step(Icons.add_sharp, label: w.add(product.name), filled: true, onTap: canAdd ? () => put(count + 1) : null, onHold: canAdd ? type : null),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.icon, {required this.label, required this.onTap, this.onHold, this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onHold;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Semantics(
      container: true,
      button: true,
      enabled: !off,
      label: label,
      child: Material(
        color: off ? Tint.line : (filled ? Tint.carbon : Tint.sheet),
        shape: RoundedRectangleBorder(
          borderRadius: corner,
          side: filled ? BorderSide.none : const BorderSide(color: Tint.carbon, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onHold,
          child: SizedBox.square(
            dimension: 52,
            child: Icon(icon, size: 28, color: off ? Tint.soft : (filled ? Colors.white : Tint.carbon)),
          ),
        ),
      ),
    );
  }
}

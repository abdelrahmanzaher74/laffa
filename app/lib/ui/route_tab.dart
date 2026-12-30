import 'package:flutter/material.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/snapshot.dart';
import 'collect_screen.dart';
import 'customer_screen.dart';
import 'parts.dart';
import 'said.dart';
import 'sell_screen.dart';
import 'settings_screen.dart';
import 'theme.dart';

/// Today's customers in the order of the road, and what each one owes.
class RouteTab extends StatefulWidget {
  const RouteTab(this.now, {super.key, this.clock = DateTime.now});

  final Snapshot now;
  final DateTime Function() clock;

  @override
  State<RouteTab> createState() => _RouteTabState();
}

class _RouteTabState extends State<RouteTab> {
  var _everyone = false;
  var _looking = '';

  @override
  Widget build(BuildContext context) {
    final w = context.w, now = widget.now, today = widget.clock();
    final route = now.route(today.weekday);
    final done = route.where((c) => now.visited.contains(c.id)).length;
    final next = route.where((c) => !now.visited.contains(c.id)).firstOrNull;
    final everyone = [
      for (final c in now.customers)
        if (c.name.contains(_looking) || c.address.contains(_looking)) c,
    ];
    return LaffaPage(
      title: w.routeToday,
      canGoBack: false,
      subtitle: Text(route.isEmpty ? w.day(today) : '${w.day(today)}  ·  ${w.visitedOf(done, route.length)}'),
      trailing: IconButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
        tooltip: w.settings,
        color: Colors.white,
        iconSize: 26,
        icon: const Icon(Icons.settings_sharp),
      ),
      bottom: _everyone || next == null ? null : _NextStop(next),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Choice(
                options: [(false, w.routeToday), (true, w.allCustomers)],
                chosen: _everyone,
                onChoose: (everyone) => setState(() {
                  _everyone = everyone;
                  _looking = '';
                }),
              ),
            ),
          ),
          if (_everyone && now.customers.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: TextField(
                  onChanged: (text) => setState(() => _looking = text.trim()),
                  decoration: InputDecoration(hintText: w.search, prefixIcon: const Icon(Icons.search_sharp)),
                ),
              ),
            ),
          if (_everyone ? everyone.isEmpty : route.isEmpty)
            SliverToBoxAdapter(
              child: Nothing(
                now.customers.isEmpty
                    ? w.noCustomers
                    : _everyone
                    ? w.nothingFound
                    : w.noRouteToday,
              ),
            )
          else
            SliverList.builder(
              itemCount: _everyone ? everyone.length : route.length,
              itemBuilder: (context, i) => _everyone
                  ? _Stop(everyone[i])
                  : _Stop(
                      route[i],
                      number: i + 1,
                      visited: now.visited.contains(route[i].id),
                      isNext: route[i].id == next?.id,
                      first: i == 0,
                      last: i == route.length - 1,
                    ),
            ),
          if (!_everyone && route.isNotEmpty && next == null) SliverToBoxAdapter(child: Nothing(w.routeDone)),
        ],
      ),
    );
  }
}

void openCustomer(BuildContext context, Customer customer) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CustomerScreen(customer.id)));

/// One stop. On the route, the stops hang on a line like a bus map, because their order matters.
class _Stop extends StatelessWidget {
  const _Stop(
    this.customer, {
    this.number,
    this.visited = false,
    this.isNext = false,
    this.first = false,
    this.last = false,
  });

  final Customer customer;
  final int? number;
  final bool visited, isNext, first, last;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final wide = MediaQuery.sizeOf(context).width;
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final big = bigLetters(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final owing = customer.balance == 0
        ? [Text(w.owesNothing, style: small)]
        : [
            Text(customer.balance > 0 ? w.owes : w.inCredit, style: small),
            MoneyText(customer.balance.abs(), size: 18),
          ];
    return Material(
      color: isNext ? const Color(0xFFF3F5FC) : Tint.sheet,
      shape: const Border(bottom: BorderSide(color: Tint.line)),
      child: InkWell(
        onTap: () => openCustomer(context, customer),
        child: Stack(
          children: [
            if (number != null)
              PositionedDirectional(
                start: 29,
                top: 0,
                bottom: 0,
                child: Column(
                  children: [
                    Expanded(child: Container(width: 3, color: first ? Colors.transparent : Tint.carbon)),
                    Expanded(child: Container(width: 3, color: last ? Colors.transparent : Tint.carbon)),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
              child: Row(
                children: [
                  if (number != null) ...[
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: visited || isNext ? Tint.carbon : Tint.sheet,
                        border: Border.all(color: Tint.carbon, width: 2),
                      ),
                      child: visited
                          ? const Icon(Icons.check_sharp, size: 22, color: Colors.white)
                          : Text(
                              '$number',
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: isNext ? Colors.white : Tint.carbon),
                            ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: visited ? Tint.soft : Tint.text,
                          ),
                        ),
                        if (customer.address.isNotEmpty) Text(customer.address, style: small),
                        if (big) Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: owing),
                      ],
                    ),
                  ),
                  if (!big) ...[
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(minWidth: wide * .27, maxWidth: wide * .34),
                      child: Column(
                        // On the right in both languages, so that the amounts stand under each other
                        crossAxisAlignment: rightToLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                        children: owing,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The next shop, with its two jobs right under the thumb.
class _NextStop extends StatelessWidget {
  const _NextStop(this.customer);

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${w.next}: ', style: const TextStyle(color: Tint.soft)),
                    TextSpan(text: customer.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: BigButton(w.sell, icon: Icons.receipt_sharp, onTap: () => openSale(context, customer.id)),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: BigButton(w.collect, tone: Tone.white, onTap: () => openCollection(context, customer.id)),
            ),
          ],
        ),
      ],
    );
  }
}

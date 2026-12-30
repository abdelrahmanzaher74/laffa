import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/office_link.dart';
import '../data/snapshot.dart';
import '../state/book_cubit.dart';
import '../state/sender.dart';
import 'book_tab.dart';
import 'close_tab.dart';
import 'route_tab.dart';
import 'said.dart';
import 'theme.dart';
import 'van_tab.dart';

/// The book as it is now, for screens that exist only while somebody is signed in.
class WithBook extends StatelessWidget {
  const WithBook({super.key, required this.builder});

  final Widget Function(BuildContext context, Snapshot now) builder;

  @override
  Widget build(BuildContext context) => BlocBuilder<BookCubit, BookState>(
    // On the way out, a screen keeps what it had until it is gone
    buildWhen: (_, after) => after is BookOpen,
    builder: (context, state) => state is BookOpen ? builder(context, state.now) : const SizedBox(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) => PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: IndexedStack(
            index: _tab,
            children: [RouteTab(now), VanTab(now), BookTab(now), CloseTab(now)],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The book itself says it in full
            if (_tab != 2) OutboxStrip(now, onTap: () => setState(() => _tab = 2)),
            _Tabs(chosen: _tab, onChoose: (tab) => setState(() => _tab = tab)),
          ],
        ),
      ),
    ),
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.chosen, required this.onChoose});

  final int chosen;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    final tabs = [
      (Icons.signpost_sharp, w.tabRoute),
      (Icons.local_shipping_sharp, w.tabVan),
      (Icons.receipt_long_sharp, w.tabBook),
      (Icons.fact_check_sharp, w.tabClose),
    ];
    return Material(
      color: Tint.sheet,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, (icon, label)) in tabs.indexed)
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  selected: i == chosen,
                  child: InkWell(
                    onTap: () => onChoose(i),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(width: 4, color: i == chosen ? Tint.carbon : Colors.transparent)),
                      ),
                      padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
                      child: Column(
                        children: [
                          Icon(icon, size: 26, color: i == chosen ? Tint.carbon : Tint.soft),
                          Text(
                            label,
                            maxLines: 1,
                            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: i == chosen ? FontWeight.w700 : FontWeight.w500,
                              color: i == chosen ? Tint.carbon : Tint.soft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Always says plainly what the office does not have yet. Pink, like the copy that is still in the book.
class OutboxStrip extends StatelessWidget {
  const OutboxStrip(this.now, {super.key, this.onTap});

  final Snapshot now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => BlocBuilder<Sender, SendState>(
    builder: (context, send) {
      final w = context.w;
      final signedOut = send.problem == LinkProblem.signedOut;
      final unsent = now.unsent > 0;
      final text = signedOut
          ? w.problemSignedOut
          : unsent
          ? w.unsent(now.unsent)
          : now.entries.isEmpty
          ? w.nothingYet
          : now.lastSent == null
          ? w.allArrived
          : w.allArrivedAt(w.time(now.lastSent!));
      final loud = unsent || signedOut;
      return Material(
        color: loud ? Tint.pink : Tint.sheet,
        shape: const Border(top: BorderSide(color: Tint.line)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              children: [
                Icon(
                  loud ? Icons.outbox_sharp : Icons.done_all_sharp,
                  size: 20,
                  color: loud ? Tint.plum : Tint.green,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: loud ? FontWeight.w600 : FontWeight.w400,
                      color: loud ? Tint.plum : Tint.text,
                    ),
                  ),
                ),
                if (now.demo) Text(w.demoBadge, style: const TextStyle(fontSize: 14, color: Tint.soft)),
              ],
            ),
          ),
        ),
      );
    },
  );
}

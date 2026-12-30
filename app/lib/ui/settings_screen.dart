import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/van_book.dart';
import '../state/language_cubit.dart';
import 'home_screen.dart';
import 'parts.dart';
import 'said.dart';
import 'theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _leave(BuildContext context) async {
    final w = context.w;
    try {
      await context.read<VanBook>().leave();
      if (context.mounted) await context.read<VanBook>().saveSetting('device', newId());
    } on NotSavedException {
      if (context.mounted) say(context, w.signOutBlocked);
    }
  }

  @override
  Widget build(BuildContext context) => WithBook(
    builder: (context, now) {
      final w = context.w, language = context.watch<LanguageCubit>();
      Widget fact(String name, Widget value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(child: Text(name, style: const TextStyle(color: Tint.soft))),
            const SizedBox(width: 12),
            Flexible(child: value),
          ],
        ),
      );
      return LaffaPage(
        title: w.settings,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(w.language, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Choice(options: const [('ar', 'عربي'), ('en', 'English')], chosen: language.state.languageCode, onChoose: language.choose),
            const SizedBox(height: 20),
            Paper(
              child: Column(
                children: [
                  fact(w.rep, Text(now.rep.name, textAlign: TextAlign.end)),
                  const Divider(),
                  fact(w.company, Text(now.company.name, textAlign: TextAlign.end)),
                  if (now.company.phone.isNotEmpty) ...[
                    const Divider(),
                    fact(w.companyPhone, Text(now.company.phone, textDirection: TextDirection.ltr)),
                  ],
                  const Divider(),
                  fact(w.bookTitle, Serial('${now.book}')),
                  const Divider(),
                  fact(
                    w.discountLimit,
                    Text('${formatPounds(now.rep.discountLimit).replaceFirst('.00', '')}%', textDirection: TextDirection.ltr),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            BigButton(now.demo ? w.leaveDemo : w.signOut, tone: Tone.white, onTap: () => _leave(context)),
            const SizedBox(height: 6),
            Text(now.demo ? w.leaveDemoHint : w.signOutHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => showLicensePage(context: context, applicationName: w.appName, applicationVersion: '1.0.0'),
                child: Text(w.licences),
              ),
            ),
          ],
        ),
      );
    },
  );
}

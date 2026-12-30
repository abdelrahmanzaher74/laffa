import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laffa_core/laffa_core.dart';

import '../data/office_link.dart';
import '../data/van_book.dart';
import '../state/language_cubit.dart';
import '../state/sender.dart';
import 'parts.dart';
import 'said.dart';
import 'theme.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  var _busy = false;

  Future<void> _tryDemo() async {
    setState(() => _busy = true);
    await context.read<VanBook>().startDemo(arabic: context.read<LanguageCubit>().arabic);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.w, language = context.read<LanguageCubit>();
    return Scaffold(
      backgroundColor: Tint.carbon,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, space) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: space.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => language.choose(language.arabic ? 'en' : 'ar'),
                        child: Text(w.otherLanguage, style: const TextStyle(color: Colors.white, fontSize: 17)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            child: Text(
                              w.appName,
                              style: const TextStyle(fontFamily: signFont, fontSize: 110, height: 1.15, color: Colors.white),
                            ),
                          ),
                          Text(w.welcomeLine, style: const TextStyle(fontSize: 21, height: 1.4, color: Colors.white)),
                        ],
                      ),
                    ),
                    Paper(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BigButton(w.tryDemo, onTap: _busy ? null : _tryDemo),
                          const SizedBox(height: 8),
                          Text(w.tryDemoHint, style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 16),
                          BigButton(
                            w.haveCode,
                            tone: Tone.white,
                            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SignInScreen())),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _address = TextEditingController();
  final _code = TextEditingController();
  var _busy = false;
  String? _problem;

  @override
  void dispose() {
    _address.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final w = context.w;
    final office = officeAddress(_address.text);
    final code = latinDigits(_code.text).replaceAll(RegExp('[^0-9]'), '');
    if (office == null || code.length != 8) {
      return setState(() => _problem = office == null ? w.badAddress : w.badCode);
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final book = context.read<VanBook>(), sender = context.read<Sender>();
    try {
      // The same for every try from this phone, so an answer that got lost can be asked for again
      final device = await book.setting('device') ?? newId();
      await book.saveSetting('device', device);
      if (!mounted) return;
      final reply = await context.read<OfficeLink>().signIn(office, SignInRequest(code: code, device: device));
      await book.start(reply, office);
      await sender.send();
    } on LinkException catch (failure) {
      if (mounted) setState(() => _problem = problemText(w, failure.problem));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.w;
    return LaffaPage(
      title: w.signInTitle,
      bottom: BigButton(w.signIn, onTap: _busy ? null : _signIn),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_problem != null) ...[Warning(_problem!), const SizedBox(height: 16)],
          Text(w.officeAddress, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: _address,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 4),
          Text(w.officeAddressHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          Text(w.officeCode, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: _code,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontFamily: serialFont, fontWeight: FontWeight.w700, fontSize: 26),
            onSubmitted: (_) => _busy ? null : _signIn(),
          ),
          const SizedBox(height: 16),
          Text(w.signInOnce, style: const TextStyle(color: Tint.soft)),
        ],
      ),
    );
  }
}

String problemText(Words w, LinkProblem problem) => switch (problem) {
  LinkProblem.noConnection => w.problemNoConnection,
  LinkProblem.trouble => w.problemTrouble,
  LinkProblem.signedOut => w.problemSignedOut,
  LinkProblem.wrongCode => w.problemWrongCode,
  LinkProblem.codeUsed => w.problemCodeUsed,
  LinkProblem.tooManyTries => w.problemTooMany,
};

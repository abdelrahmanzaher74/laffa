import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/office_link.dart';
import 'data/van_book.dart';
import 'state/book_cubit.dart';
import 'state/language_cubit.dart';
import 'state/sender.dart';
import 'ui/home_screen.dart';
import 'ui/said.dart';
import 'ui/theme.dart';
import 'ui/welcome_screen.dart';

class LaffaApp extends StatefulWidget {
  const LaffaApp({super.key, required this.book, required this.link, this.language, this.automatic = true});

  final VanBook book;
  final OfficeLink link;
  final String? language;

  /// Whether the outbox empties by itself. Tests do it by hand.
  final bool automatic;

  @override
  State<LaffaApp> createState() => _LaffaAppState();
}

class _LaffaAppState extends State<LaffaApp> {
  late final Sender _sender = Sender(widget.book, widget.link, DemoOfficeLink(widget.book), automatic: widget.automatic);
  late final AppLifecycleListener _lifecycle;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _sender.nudge);
    _sender.nudge();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _sender.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: widget.book),
      RepositoryProvider.value(value: widget.link),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => BookCubit(widget.book), lazy: false),
        BlocProvider(create: (_) => LanguageCubit(widget.book, saved: widget.language)),
        BlocProvider.value(value: _sender),
      ],
      child: BlocBuilder<LanguageCubit, Locale>(
        builder: (context, locale) => MaterialApp(
          navigatorKey: _navigator,
          onGenerateTitle: (context) => context.w.appName,
          debugShowCheckedModeBanner: false,
          theme: laffaTheme(),
          locale: locale,
          supportedLocales: Words.supportedLocales,
          localizationsDelegates: Words.localizationsDelegates,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Tint.sheet,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
            child: child!,
          ),
          home: BlocConsumer<BookCubit, BookState>(
            // Signing in and out changes the ground under every open screen
            listenWhen: (before, after) => (before is SignedOut) != (after is SignedOut),
            listener: (_, _) => _navigator.currentState?.popUntil((route) => route.isFirst),
            builder: (context, state) => switch (state) {
              BookLoading() => const Scaffold(backgroundColor: Tint.carbon),
              SignedOut() => const WelcomeScreen(),
              BookOpen() => const HomeScreen(),
            },
          ),
        ),
      ),
    ),
  );
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/snapshot.dart';
import '../data/van_book.dart';

/// What the phone's book says now. Every screen reads from here, and nothing here is
/// ever ahead of the database.
sealed class BookState {
  const BookState();
}

/// The first read after the app starts.
class BookLoading extends BookState {
  const BookLoading();
}

class SignedOut extends BookState {
  const SignedOut();
}

class BookOpen extends BookState {
  const BookOpen(this.now);
  final Snapshot now;
}

class BookCubit extends Cubit<BookState> {
  BookCubit(VanBook book) : super(const BookLoading()) {
    _changes = book.watch().listen((now) => emit(now == null ? const SignedOut() : BookOpen(now)));
  }

  late final StreamSubscription<Snapshot?> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}

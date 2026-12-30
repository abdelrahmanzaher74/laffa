import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/office_link.dart';
import '../data/van_book.dart';

class SendState {
  const SendState({this.busy = false, this.problem});

  final bool busy;

  /// Why the last try did not reach the office. Null when it did.
  final LinkProblem? problem;
}

/// Empties the outbox whenever the office can be reached: after every receipt,
/// when the app comes back to the screen, and again and again while it is open.
class Sender extends Cubit<SendState> {
  Sender(this._book, this._link, this._demoLink, {this.automatic = true}) : super(const SendState());

  final VanBook _book;
  final OfficeLink _link;
  final OfficeLink _demoLink;

  /// Off in tests, which call [send] themselves.
  final bool automatic;

  Timer? _timer;
  Future<void>? _running;
  var _again = false;
  var _failures = 0;

  /// Something new was written. Sends it without anyone waiting for the result.
  void nudge() {
    if (automatic) unawaited(send());
  }

  /// One round at a time. A call during a round makes it go once more, so a
  /// receipt that was written meanwhile does not wait.
  Future<void> send() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _rounds().whenComplete(() => _running = null);
  }

  Future<void> _rounds() async {
    _timer?.cancel();
    emit(SendState(busy: true, problem: state.problem));
    LinkProblem? problem;
    var signedIn = true;
    try {
      do {
        _again = false;
        signedIn = await _oneBatch();
      } while (_again && signedIn && !isClosed);
    } on LinkException catch (failure) {
      problem = failure.problem;
    } catch (error, stack) {
      // Whatever it was, the receipts are still in the outbox. Sending must not stop for good because of it
      addError(error, stack);
      problem = LinkProblem.trouble;
    }
    if (isClosed) return;
    emit(SendState(problem: problem));
    _failures = problem == null ? 0 : _failures + 1;
    if (automatic && signedIn && problem != LinkProblem.signedOut) _timer = Timer(_pause, nudge);
  }

  /// 15 seconds after the first failure, then longer, up to two minutes. Every three minutes when all is well.
  Duration get _pause => _failures == 0 ? const Duration(minutes: 3) : Duration(seconds: (15 * _failures).clamp(15, 120));

  Future<bool> _oneBatch() async {
    final batch = await _book.nextBatch();
    if (batch == null) return false;
    final link = batch.token.isEmpty ? _demoLink : _link;
    final reply = await link.sync(batch.office, batch.token, batch.request);
    await _book.apply(reply, token: batch.token);
    // More may be waiting than fits in one request
    if (batch.request.docs.isNotEmpty) _again = true;
    return true;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

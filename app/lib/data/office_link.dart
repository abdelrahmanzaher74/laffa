import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:laffa_core/laffa_core.dart';

import 'snapshot.dart';
import 'van_book.dart';

enum LinkProblem {
  /// No network, or the office does not answer.
  noConnection,

  /// Something answered, but not the way the office does. A hotel sign-in page, for example.
  trouble,

  /// The office does not know this phone any more.
  signedOut,
  wrongCode,
  codeUsed,
  tooManyTries,
}

class LinkException implements Exception {
  const LinkException(this.problem);
  final LinkProblem problem;

  @override
  String toString() => 'LinkException(${problem.name})';
}

/// The way to the office.
abstract interface class OfficeLink {
  Future<SignInReply> signIn(Uri office, SignInRequest request);
  Future<SyncReply> sync(Uri office, String token, SyncRequest request);
}

class HttpOfficeLink implements OfficeLink {
  HttpOfficeLink({this.patience = const Duration(seconds: 25)});

  final Duration patience;

  @override
  Future<SignInReply> signIn(Uri office, SignInRequest request) async =>
      _read(await _post(office, 'api/signin', request.toJson()), SignInReply.fromJson);

  @override
  Future<SyncReply> sync(Uri office, String token, SyncRequest request) async =>
      _read(await _post(office, 'api/sync', request.toJson(), token: token), SyncReply.fromJson);

  T _read<T>(Map<String, dynamic> json, T Function(Map<String, dynamic>) read) {
    try {
      return read(json);
    } catch (_) {
      // The answer is not from an office we understand. Nothing is lost: the outbox stays as it is
      throw const LinkException(LinkProblem.trouble);
    }
  }

  Future<Map<String, dynamic>> _post(Uri office, String path, Object body, {String? token}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await _exchange(client, office.replace(path: '${office.path}/$path'), body, token).timeout(patience);
    } on TimeoutException {
      throw const LinkException(LinkProblem.noConnection);
    } on TlsException {
      throw const LinkException(LinkProblem.trouble);
    } on IOException {
      throw const LinkException(LinkProblem.noConnection);
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _exchange(HttpClient client, Uri uri, Object body, String? token) async {
    final request = await client.postUrl(uri);
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    if (token != null) request.headers.set('Authorization', 'Bearer $token');
    request.add(utf8.encode(jsonEncode(body)));
    final response = await request.close();
    // A sign-in page may be in an old Arabic encoding. It must not stop the app, only be told apart from the office
    final text = await const Utf8Decoder(allowMalformed: true).bind(response).join();
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      json = null;
    }
    final error = json is Map ? json['error'] : null;
    if (response.statusCode == 200 && json is Map<String, dynamic>) return json;
    throw LinkException(switch ((response.statusCode, error)) {
      (401, 'signed_out') => LinkProblem.signedOut,
      (403, 'wrong_code') => LinkProblem.wrongCode,
      (403, 'code_used') => LinkProblem.codeUsed,
      (429, _) => LinkProblem.tooManyTries,
      _ => LinkProblem.trouble,
    });
  }
}

/// The office of the demo company. It lives inside the app, and is reachable only
/// while the practice connection is on.
class DemoOfficeLink implements OfficeLink {
  DemoOfficeLink(this._book);

  final VanBook _book;

  @override
  Future<SignInReply> signIn(Uri office, SignInRequest request) => throw const LinkException(LinkProblem.trouble);

  @override
  Future<SyncReply> sync(Uri office, String token, SyncRequest request) async {
    final phone = await _book.read();
    if (phone == null || !phone.practiceNetwork) throw const LinkException(LinkProblem.noConnection);
    final docs = request.docs.map(Doc.fromJson).toList();
    final ids = docs.map((d) => d.id).toSet();
    final touched = docs.map((d) => d.customerId).nonNulls.toSet();
    // The phone shows balances with everything unsent. The office knows only what it has now
    int later(Customer c) => phone.entries
        .where((e) => e.delivery != Delivery.arrived && e.doc.customerId == c.id && !ids.contains(e.doc.id))
        .fold(0, (sum, e) => sum + e.doc.balanceChange);
    return SyncReply(
      accepted: [for (final doc in docs) doc.id],
      cursor: request.cursor + 1,
      customers: [
        for (final c in phone.customers)
          if (touched.contains(c.id)) c.owing(c.balance - later(c)),
      ],
      // After a closed day the warehouse fills the van again
      loads: [
        if (docs.any((d) => d is DayClose)) Load(id: newId(), at: DateTime.now(), pieces: DemoCompany(arabic: true).load),
      ],
      rep: phone.rep,
      company: phone.company,
    );
  }
}

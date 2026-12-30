import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:laffa_core/laffa_core.dart';
import 'package:shelf/shelf.dart';

import 'office.dart';
import 'pages.dart';
import 'password.dart';

const _biggestBody = 4 * 1024 * 1024;

/// Everything the program answers: `/api/` for the phones, the rest for the office's browser.
class OfficeWeb {
  OfficeWeb(this._office, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final Office _office;
  final DateTime Function() _now;
  final _wrong = <String, List<DateTime>>{};

  FutureOr<Response> call(Request request) async {
    try {
      final path = request.url.path;
      final response = path.startsWith('api/') ? await _api(request, path) : await _page(request, path);
      return response.change(headers: _headers);
    } on _TooBig {
      return Response(413);
    } on _TooManyTries {
      return Response(429, headers: {'Retry-After': '600'});
    } catch (error, stack) {
      stderr.writeln('$error\n$stack');
      return Response.internalServerError(body: 'error');
    }
  }

  static const _headers = {
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'DENY',
    'Referrer-Policy': 'same-origin',
    'Content-Security-Policy': "default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'",
  };

  // Phones

  Future<Response> _api(Request request, String path) async {
    if (request.method != 'POST') return Response(405);
    final Object? body;
    try {
      body = jsonDecode(await _body(request));
    } on FormatException {
      return _json(400, {'error': 'unreadable'});
    }
    if (body is! Map<String, dynamic>) return _json(400, {'error': 'unreadable'});
    try {
      switch (path) {
        case 'api/signin':
          return _guarded(request, () => _json(200, _office.signIn(SignInRequest.fromJson(body as Map<String, dynamic>)).toJson()));
        case 'api/sync':
          final token = request.headers['authorization']?.replaceFirst('Bearer ', '') ?? '';
          final phone = _office.phoneWith(token);
          if (phone == null) return _json(401, {'error': 'signed_out'});
          return _json(200, _office.sync(phone, SyncRequest.fromJson(body)).toJson());
      }
      return _json(404, {'error': 'not_found'});
    } on SignInRefused catch (refused) {
      return _json(403, {'error': refused.reason});
    } on FormatException {
      return _json(400, {'error': 'unreadable'});
    }
  }

  Response _json(int status, Object body) =>
      Response(status, body: jsonEncode(body), headers: {'Content-Type': 'application/json; charset=utf-8'});

  /// Ten wrong codes or passwords from one address, then a ten-minute wait.
  Response _guarded(Request request, Response Function() attempt) {
    final info = request.context['shelf.io.connection_info'];
    final from = info is HttpConnectionInfo ? info.remoteAddress.address : '?';
    final now = _now();
    final recent = (_wrong[from] ?? []).where((t) => now.difference(t).inMinutes < 10).toList();
    if (recent.length >= 10) throw _TooManyTries();
    void remember() => _wrong[from] = [...recent, now];
    try {
      final response = attempt();
      response.statusCode < 400 ? _wrong.remove(from) : remember();
      return response;
    } on SignInRefused {
      remember();
      rethrow;
    }
  }

  Future<String> _body(Request request) async {
    final bytes = BytesBuilder(copy: false);
    await for (final part in request.read()) {
      bytes.add(part);
      if (bytes.length > _biggestBody) throw _TooBig();
    }
    return utf8.decode(bytes.takeBytes(), allowMalformed: true);
  }

  // The office page

  Future<Response> _page(Request request, String path) async {
    final file = _files[path];
    if (file != null) return _file(path, file);

    final cookies = _cookies(request);
    final pages = Pages(_office, arabic: cookies['lang'] != 'en', now: _now());
    if (path == 'lang/ar' || path == 'lang/en') {
      return _go('/', cookie: 'lang=${path.substring(5)}; Path=/; Max-Age=31536000; SameSite=Lax');
    }

    var form = const <String, String>{};
    if (request.method == 'POST') {
      // A form on another site must not be able to act for the office
      final origin = request.headers['origin'];
      if (origin != null && Uri.tryParse(origin)?.authority != request.headers['host']) return Response.forbidden('origin');
      form = Uri.splitQueryString(await _body(request));
    } else if (request.method != 'GET' && request.method != 'HEAD') {
      return Response(405);
    }

    if (path == 'login') {
      if (request.method == 'GET') return _html(pages.login());
      return _guarded(request, () {
        if (!_office.checkPassword(form['password'] ?? '')) return _html(pages.login(wrong: true), status: 403);
        return _go('/', cookie: 'office=${_session()}; Path=/; HttpOnly; SameSite=Strict; Max-Age=43200');
      });
    }
    if (!_signedIn(cookies['office'])) return _go('/login');
    if (path == 'logout') return _go('/login', cookie: 'office=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0');

    final answer = request.method == 'POST' ? pages.save(path, form) : pages.show(path, request.url.queryParameters);
    return switch (answer) {
      ShowPage(:final html, :final status) => _html(html, status: status),
      GoTo(:final path) => _go(path),
    };
  }

  String _session() {
    final until = _now().add(const Duration(hours: 12)).millisecondsSinceEpoch;
    return '$until.${_sign('$until')}';
  }

  bool _signedIn(String? cookie) {
    final parts = (cookie ?? '').split('.');
    if (parts.length != 2 || !sameText(parts[1], _sign(parts[0]))) return false;
    return int.parse(parts[0]) > _now().millisecondsSinceEpoch;
  }

  String _sign(String text) => Hmac(sha256, utf8.encode(_office.sessionKey)).convert(utf8.encode(text)).toString();

  Map<String, String> _cookies(Request request) => {
    for (final part in (request.headers['cookie'] ?? '').split(';'))
      if (part.contains('=')) part.split('=').first.trim(): part.substring(part.indexOf('=') + 1).trim(),
  };

  Response _html(String html, {int status = 200}) =>
      Response(status, body: html, headers: {'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store'});

  Response _go(String path, {String? cookie}) =>
      Response.seeOther(path, headers: {'Set-Cookie': ?cookie, 'Cache-Control': 'no-store'});

  static const _files = {
    'style.css': 'text/css; charset=utf-8',
    'Rubik.ttf': 'font/ttf',
    'Lalezar.ttf': 'font/ttf',
    'CourierPrime-Bold.ttf': 'font/ttf',
    'icon.svg': 'image/svg+xml',
  };

  Future<Response> _file(String name, String type) async {
    final uri = await Isolate.resolvePackageUri(Uri.parse('package:laffa_server/web/$name'));
    final file = File.fromUri(uri!);
    return Response.ok(file.openRead(), headers: {'Content-Type': type, 'Cache-Control': 'max-age=3600'});
  }
}

class _TooBig implements Exception {}

class _TooManyTries implements Exception {}

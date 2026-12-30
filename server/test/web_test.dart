import 'dart:convert';

import 'package:laffa_core/laffa_core.dart';
import 'package:laffa_server/laffa_server.dart';
import 'package:laffa_server/src/password.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'help.dart';

void main() {
  late Office office;
  late OfficeWeb web;
  var now = DateTime(2026, 12, 30, 12);
  late String cookie;

  Future<Response> send(String method, String path, {Object? body, Map<String, String> headers = const {}}) async =>
      await web(Request(method, Uri.parse('http://office.test/$path'), body: body, headers: {'host': 'office.test', ...headers}));

  Future<Response> get(String path) => send('GET', path, headers: {'cookie': cookie});
  Future<String> read(String path) async => (await get(path)).readAsString();
  Future<Response> post(String path, Map<String, String> form, {Map<String, String> headers = const {}}) => send(
    'POST',
    path,
    body: form.entries.map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}').join('&'),
    headers: {'cookie': cookie, ...headers},
  );

  setUp(() async {
    office = newOffice()..setPassword('correct horse');
    web = OfficeWeb(office, clock: () => now);
    cookie = '';
    final answer = await post('login', {'password': 'correct horse'});
    cookie = '${answer.headers['set-cookie']!.split(';').first}; lang=en';
  });
  tearDown(() => office.close());

  group('the door', () {
    test('every page needs the password', () async {
      cookie = '';
      for (final path in ['', 'docs', 'products', 'customers', 'reps', 'settings', 'load/demo-rep', 'customers/demo-c1']) {
        final answer = await get(path);
        expect(answer.statusCode, 303, reason: path);
        expect(answer.headers['location'], '/login');
      }
      expect((await post('products/new', {'name': 'x'})).headers['location'], '/login');
      cookie = 'office=99999999999999.abc';
      expect((await get('')).statusCode, 303);
    });

    test('a session ends after twelve hours, and when the password changes', () async {
      expect((await get('')).statusCode, 200);
      now = now.add(const Duration(hours: 13));
      expect((await get('')).statusCode, 303);
      now = now.subtract(const Duration(hours: 13));
      office.setPassword('another one');
      expect((await get('')).statusCode, 303);
    });

    test('the real password hash is slow, and still matches', () {
      final saved = hashPassword('correct horse');
      expect(saved, startsWith('150000:'));
      expect(passwordMatches('correct horse', saved), isTrue);
      expect(passwordMatches('Correct horse', saved), isFalse);
    });

    test('ten wrong passwords, then a wait', () async {
      for (var i = 0; i < 10; i++) {
        expect((await post('login', {'password': 'no'})).statusCode, 403);
      }
      expect((await post('login', {'password': 'correct horse'})).statusCode, 429);
      now = now.add(const Duration(minutes: 11));
      expect((await post('login', {'password': 'correct horse'})).statusCode, 303);
    });

    test('ten wrong codes from a phone, then a wait', () async {
      Future<int> guess(String code) async => (await send('POST', 'api/signin', body: jsonEncode({'code': code, 'device': 'd'}))).statusCode;
      for (var i = 0; i < 10; i++) {
        expect(await guess('1'), 403);
      }
      expect(await guess(office.newCode(demo.rep.id)), 429);
    });

    test('a form on another site cannot act for the office', () async {
      final answer = await post('settings', {'name': 'Hacked'}, headers: {'origin': 'http://evil.test'});
      expect(answer.statusCode, 403);
      expect(office.company.name, demo.company.name);
      expect((await post('settings', {'name': 'New name'}, headers: {'origin': 'http://office.test'})).statusCode, 303);
      expect(office.company.name, 'New name');
    });
  });

  group('phones', () {
    Future<(int, Object?)> api(String path, Object? body, {String? token}) async {
      final answer = await send('POST', 'api/$path', body: jsonEncode(body), headers: {'authorization': ?(token == null ? null : 'Bearer $token')});
      return (answer.statusCode, jsonDecode(await answer.readAsString()));
    }

    test('sign in, send and hear back over JSON', () async {
      final (status, json) = await api('signin', {'code': office.newCode(demo.rep.id), 'device': 'd'});
      expect(status, 200);
      final reply = SignInReply.fromJson(json as Map<String, dynamic>);
      final (_, news) = await api('sync', SyncRequest(cursor: reply.news.cursor, docs: []).toJson(), token: reply.token);
      expect(SyncReply.fromJson(news as Map<String, dynamic>).cursor, reply.news.cursor);
    });

    test('bad requests get an answer, not a crash', () async {
      expect((await api('sync', {'cursor': 0, 'docs': <Object>[]}, token: 'made-up')).$1, 401);
      expect((await api('signin', {'code': 5})).$1, 400);
      expect((await api('nothing', <String, Object>{})).$1, 404);
      expect((await send('POST', 'api/signin', body: 'not json')).statusCode, 400);
      expect((await send('POST', 'api/signin', body: '[]')).statusCode, 400);
      expect((await send('GET', 'api/sync')).statusCode, 405);
      expect((await send('POST', 'api/signin', body: 'x' * (5 * 1024 * 1024))).statusCode, 413);
    });
  });

  group('pages', () {
    test('every page opens in both languages', () async {
      final phone = TestPhone(office);
      final sale = phone.sale(discount: 5000), collection = phone.collect(100);
      phone.send([sale, collection]);
      final paths = ['', 'docs', 'docs?kind=sale&rep=demo-rep&day=2026-12-30', 'docs/${sale.id}', 'docs/${collection.id}', 'products',
        'products/new', 'products/${sugar.id}', 'customers', 'customers/new', 'customers/${shop.id}', 'reps', 'reps/new', 'reps/demo-rep', 'load/demo-rep', 'settings'];
      for (final path in paths) {
        expect((await get(path)).statusCode, 200, reason: path);
      }
      expect(await read('docs/${sale.id}'), allOf(contains('Discount over the limit'), contains(sale.number)));
      cookie = cookie.replaceFirst('lang=en', 'lang=ar');
      expect(await read('docs/${sale.id}'), allOf(contains('dir="rtl"'), contains('خصم أكبر من المسموح')));
      expect((await get('docs/unknown')).statusCode, 404);
    });

    test('names are shown as text, never run as HTML', () async {
      office.saveCustomer(const Customer(id: 'x', name: '<script>alert(1)</script>', address: '"><img src=x>'), repId: demo.rep.id);
      for (final path in ['customers', 'customers/x']) {
        final html = await read(path);
        expect(html, isNot(contains('<script>')));
        expect(html, isNot(contains('<img')));
      }
    });

    test('add a product, then change its price', () async {
      await post('products/new', {'name': 'Rice 1 kg', 'perCarton': '١٠', 'piecePrice': '٣٢٫٥', 'cartonPrice': '320', 'active': 'on'});
      final rice = office.products().firstWhere((p) => p.name == 'Rice 1 kg');
      expect((rice.perCarton, rice.piecePrice, rice.cartonPrice, rice.active), (10, 3250, 32000, true));
      await post('products/${rice.id}', {'name': 'Rice 1 kg', 'perCarton': '10', 'piecePrice': '33', 'cartonPrice': '325'});
      expect(office.products().firstWhere((p) => p.id == rice.id).active, isFalse);
    });

    test('a customer with a route day, a limit and a first balance', () async {
      await post('customers/new', {'name': 'New shop', 'rep': demo.rep.id, 'day6': 'on', 'day1': 'on', 'position': '4', 'creditLimit': '', 'balance': '12.50'});
      final c = office.customers().firstWhere((c) => c.customer.name == 'New shop').customer;
      expect((c.balance, c.creditLimit, c.position), (1250, null, 4));
      expect([c.visitedOn(6), c.visitedOn(1), c.visitedOn(2)], [true, true, false]);
      await post('adjust/${c.id}', {'way': 'less', 'amount': '10', 'note': 'Paid at the office'});
      expect(owes(office, c.id), 250);
    });

    test('load a van, and correct a mistake below zero', () async {
      final before = office.van(demo.rep.id).goodOf(sugar.id);
      await post('load/demo-rep', {'c-${sugar.id}': '3', 'p-${sugar.id}': '4'});
      expect(office.van(demo.rep.id).goodOf(sugar.id), before + 34);
      await post('load/demo-rep', {'c-${sugar.id}': '-1'});
      expect(office.van(demo.rep.id).goodOf(sugar.id), before + 24);
      await post('load/demo-rep', {});
      expect(office.loads(demo.rep.id), hasLength(3), reason: 'an empty form is not a load');
    });

    test('a rep with a code that is shown once', () async {
      await post('reps/new', {'name': 'Sara', 'discount': '2.5'});
      final sara = office.reps().last.rep;
      expect((sara.name, sara.discountLimit), ('Sara', 250));
      final html = await (await post('code/${sara.id}', {})).readAsString();
      final code = RegExp(r'<bdi>(\d{4} \d{4})</bdi>').firstMatch(html)![1]!;
      expect(office.signIn(SignInRequest(code: code, device: 'd')).news.rep.name, 'Sara');
    });

    test('a mistake in a form saves nothing and says why', () async {
      final count = office.products().length;
      final answer = await post('products/new', {'name': 'Rice', 'perCarton': '0', 'piecePrice': '1', 'cartonPrice': '1'});
      expect(answer.statusCode, 400);
      expect(await answer.readAsString(), contains('does not fit here'));
      expect((await post('products/new', {'name': ' ', 'perCarton': '1', 'piecePrice': '1'})).statusCode, 400);
      expect((await post('products/new', {'name': 'Rice', 'perCarton': '1', 'piecePrice': '1.234'})).statusCode, 400);
      expect(office.products(), hasLength(count));
    });
  });
}

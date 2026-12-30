import 'dart:convert';

import 'package:laffa_core/laffa_core.dart';

import 'office.dart';

sealed class Answer {}

class ShowPage extends Answer {
  ShowPage(this.html, {this.status = 200});
  final String html;
  final int status;
}

class GoTo extends Answer {
  GoTo(this.path);
  final String path;
}

String esc(Object? text) => const HtmlEscape().convert('$text');

/// The office's pages: plain HTML, made here, with no script.
class Pages {
  Pages(this._office, {required this.arabic, required DateTime now}) : _now = now.toLocal();

  final Office _office;
  final bool arabic;
  final DateTime _now;

  String _t(String ar, String en) => arabic ? ar : en;
  String get _comma => arabic ? '، ' : ', ';

  // Finding the page

  Answer show(String path, Map<String, String> query) => switch (path.split('/')) {
    [''] => ShowPage(_today()),
    ['docs'] => ShowPage(_docs(query)),
    ['docs', final id] => _found(_office.doc(id), _doc),
    ['products'] => ShowPage(_products()),
    ['products', final id] => id == 'new' ? ShowPage(_product(null)) : _found(_productWith(id), _product),
    ['customers'] => ShowPage(_customers()),
    ['customers', final id] => id == 'new' ? ShowPage(_customer(null)) : _found(_customerWith(id), _customer),
    ['reps'] => ShowPage(_reps()),
    ['reps', final id] => id == 'new' ? ShowPage(_rep(null)) : _found(_repWith(id), _rep),
    ['load', final id] => _found(_repWith(id), _load),
    ['settings'] => ShowPage(_settings()),
    _ => ShowPage(_page('', '<p>${_t('الصفحة دي مش موجودة.', 'There is no such page.')}</p>'), status: 404),
  };

  Answer _found<T>(T? thing, String Function(T) page) => thing == null ? show('nothing', const {}) : ShowPage(page(thing));

  Product? _productWith(String id) => _office.products().where((p) => p.id == id).firstOrNull;
  ({Customer customer, String? repId})? _customerWith(String id) =>
      _office.customers().where((c) => c.customer.id == id).firstOrNull;
  Rep? _repWith(String id) => _office.reps().map((r) => r.rep).where((r) => r.id == id).firstOrNull;

  // Saving a form

  Answer save(String path, Map<String, String> form) {
    try {
      switch (path.split('/')) {
        case ['products', final id]:
          final perCarton = _number(form['perCarton'], min: 1, max: 10000);
          final piece = _money(form['piecePrice']);
          _office.saveProduct(
            Product(
              id: id == 'new' ? newId() : id,
              name: _text(form['name']),
              perCarton: perCarton,
              piecePrice: piece,
              cartonPrice: perCarton == 1 ? piece : _money(form['cartonPrice']),
              active: form['active'] == 'on',
            ),
          );
          return GoTo('/products');
        case ['customers', final id]:
          _office.saveCustomer(
            Customer(
              id: id == 'new' ? newId() : id,
              name: _text(form['name']),
              address: (form['address'] ?? '').trim(),
              phone: latinDigits((form['phone'] ?? '').trim()),
              balance: id == 'new' ? _money(form['balance'], empty: 0) : 0,
              creditLimit: (form['creditLimit'] ?? '').trim().isEmpty ? null : _money(form['creditLimit']),
              days: [for (var d = 1; d <= 7; d++) if (form['day$d'] == 'on') 1 << (d - 1)].fold(0, (a, b) => a | b),
              position: _number(form['position'], empty: 0),
            ),
            repId: _repWith(form['rep'] ?? '')?.id,
          );
          return GoTo('/customers');
        case ['adjust', final id] when _customerWith(id) != null:
          final amount = _money(form['amount']);
          _office.adjust(id, form['way'] == 'more' ? amount : -amount, _text(form['note']));
          return GoTo('/customers/$id');
        case ['reps', final id]:
          final percent = _money(form['discount'], empty: 0); // 5.25 is read like money: 525
          if (percent > 10000) throw _Wrong(_t('الخصم أكبر من 100%', 'The discount is over 100%'));
          final rep = Rep(id: id == 'new' ? newId() : id, name: _text(form['name']), discountLimit: percent);
          _office.saveRep(rep);
          return GoTo('/reps/${rep.id}');
        case ['code', final id] when _repWith(id) != null:
          return ShowPage(_code(_repWith(id)!, _office.newCode(id)));
        case ['load', final id] when _repWith(id) != null:
          final pieces = <String, int>{};
          for (final p in _office.products()) {
            final cartons = _number(form['c-${p.id}'], empty: 0, min: -10000);
            final single = _number(form['p-${p.id}'], empty: 0, min: -100000);
            pieces[p.id] = cartons * p.perCarton + single;
          }
          _office.loadVan(id, pieces);
          return GoTo('/load/$id');
        case ['settings']:
          _office.saveCompany(Company(name: _text(form['name']), phone: (form['phone'] ?? '').trim()));
          return GoTo('/settings');
        case ['password']:
          final next = form['next'] ?? '';
          if (!_office.checkPassword(form['now'] ?? '')) throw _Wrong(_t('كلمة السر الحالية غلط', 'The current password is wrong'));
          if (next.length < 8) throw _Wrong(_t('كلمة السر الجديدة أقل من 8 حروف', 'The new password is shorter than 8 characters'));
          _office.setPassword(next);
          return GoTo('/login');
      }
      return show('nothing', const {});
    } on _Wrong catch (wrong) {
      return ShowPage(
        _page(
          _t('ما اتحفظش', 'Not saved'),
          '<p class="warn">${esc(wrong.why)}</p>'
          '<p>${_t('ارجع بزرار الرجوع في المتصفح، اللي كتبته لسه موجود.', 'Use your browser’s back button. What you typed is still there.')}</p>',
        ),
        status: 400,
      );
    }
  }

  String _text(String? text) {
    final clean = (text ?? '').trim();
    if (clean.isEmpty) throw _Wrong(_t('فيه خانة لازم تتكتب وفاضية', 'A field that is needed is empty'));
    if (clean.length > 200) throw _Wrong(_t('النص أطول من 200 حرف', 'The text is longer than 200 characters'));
    return clean;
  }

  int _money(String? text, {int? empty}) {
    if ((text ?? '').trim().isEmpty && empty != null) return empty;
    return parsePounds(text ?? '') ?? (throw _Wrong(_t('«$text» مش مبلغ صحيح', '“$text” is not an amount')));
  }

  int _number(String? text, {int? empty, int min = 0, int max = 1000000}) {
    final clean = (text ?? '').trim();
    if (clean.isEmpty && empty != null) return empty;
    final minus = clean.startsWith('-');
    final count = parseCount(minus ? clean.substring(1) : clean);
    final value = count == null ? null : (minus ? -count : count);
    if (value == null || value < min || value > max) throw _Wrong(_t('«$text» مش رقم مقبول هنا', '“$text” does not fit here'));
    return value;
  }

  // Parts

  String _page(String title, String body, {String at = ''}) {
    String link(String path, String text) =>
        '<a href="/$path"${at == path ? ' aria-current="page"' : ''}>$text</a>';
    return '''<!doctype html>
<html lang="${arabic ? 'ar' : 'en'}" dir="${arabic ? 'rtl' : 'ltr'}">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title.isEmpty ? 'Laffa' : title)}</title><link rel="stylesheet" href="/style.css"><link rel="icon" href="/icon.svg"></head>
<body><header><strong>${esc(_office.company.name)}</strong><nav>
${link('', _t('النهارده', 'Today'))}
${link('docs', _t('الورق', 'Receipts'))}
${link('reps', _t('المندوبين والعربيات', 'Reps and vans'))}
${link('customers', _t('العملاء', 'Customers'))}
${link('products', _t('الأصناف', 'Products'))}
${link('settings', _t('الإعدادات', 'Settings'))}
<a href="/lang/${arabic ? 'en' : 'ar'}" lang="${arabic ? 'en' : 'ar'}">${arabic ? 'English' : 'عربي'}</a>
</nav></header><main>${title.isEmpty ? '' : '<h1>${esc(title)}</h1>'}$body</main></body></html>''';
  }

  /// Pounds and piastres in two columns with a line between them, as on a paper receipt.
  String _m(int piastres) =>
      '<span class="m${piastres < 0 ? ' minus' : ''}"><b>${piastres < 0 ? '−' : ''}${poundsPart(piastres)}</b><i>${piastresPart(piastres)}</i></span>';

  String _pieces(int pieces, int perCarton) {
    if (perCarton == 1 || pieces.abs() < perCarton) return '<bdi dir="ltr">$pieces</bdi> ${_t('قطعة', 'pcs')}';
    final rest = pieces.remainder(perCarton);
    return '<bdi dir="ltr">${pieces ~/ perCarton}</bdi> ${_t('كرتونة', 'ctn')}${rest == 0 ? '' : ' + <bdi dir="ltr">$rest</bdi> ${_t('قطعة', 'pcs')}'}';
  }

  String _when(DateTime time) {
    final t = time.toLocal();
    String two(int n) => '$n'.padLeft(2, '0');
    return '<bdi class="when">${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}</bdi>';
  }

  String _kind(Doc doc) => switch (doc) {
    Sale() => _t('بيع', 'Sale'),
    GoodsReturn() => _t('مرتجع', 'Return'),
    Collection() => _t('تحصيل', 'Collection'),
    DayClose() => _t('تقفيل يوم', 'Day close'),
  };

  String _flag(String flag) => switch (flag) {
    'credit' => _t('عدّى حد الائتمان', 'Over the credit limit'),
    'discount' => _t('خصم أكبر من المسموح', 'Discount over the limit'),
    'price' => _t('سعر غير السعر الحالي', 'Not the current price'),
    'stock' => _t('أكتر من المتسجل في العربية', 'More than the van held'),
    'difference' => _t('فيه فرق', 'Does not match'),
    'late' => _t('من موبايل قديم', 'From an old phone'),
    'customer' => _t('عميل مش معروف', 'Unknown customer'),
    _ => flag,
  };

  String _flags(List<String> flags) => [for (final f in flags) '<span class="flag">${esc(_flag(f))}</span>'].join(' ');

  String _repName(String? id) => esc(id == null ? '' : _repWith(id)?.name ?? '');

  String _table(List<String> heads, Iterable<List<String>> rows, {required String empty}) => rows.isEmpty
      ? '<p class="empty">$empty</p>'
      : '<div class="wide"><table><thead><tr>${heads.map((h) => '<th>$h</th>').join()}</tr></thead><tbody>'
            '${rows.map((r) => '<tr>${r.map((c) => '<td>$c</td>').join()}</tr>').join()}</tbody></table></div>';

  String _docTable(List<Record> records) => _table(
    [
      _t('الرقم', 'Number'),
      _t('النوع', 'Kind'),
      _t('العميل', 'Customer'),
      _t('المندوب', 'Rep'),
      _t('المبلغ', 'Amount'),
      _t('كاش', 'Cash'),
      _t('الوقت', 'Time'),
      '',
    ],
    [
      for (final r in records)
        [
          '<a class="serial" href="/docs/${r.doc.id}"><bdi>${r.doc.number}</bdi></a>',
          _kind(r.doc),
          esc(switch (r.doc) {
            Sale(:final customerName) => customerName,
            GoodsReturn(:final customerName) => customerName,
            Collection(:final customerName) => customerName,
            DayClose() => '',
          }),
          _repName(r.repId),
          _m(r.doc.total),
          r.doc is DayClose ? '' : _m(r.doc.cashChange),
          _when(r.doc.at),
          _flags(r.flags),
        ],
    ],
    empty: _t('لسه مفيش ورق وصل.', 'Nothing has arrived yet.'),
  );

  String _field(String label, String name, String value, {String hint = '', String type = 'text', String extra = ''}) =>
      '<label>$label${hint.isEmpty ? '' : '<small>$hint</small>'}'
      '<input name="$name" type="$type" value="${esc(value)}" $extra></label>';

  String get _saveButton => '<button>${_t('حفظ', 'Save')}</button>';

  // Pages

  String login({bool wrong = false}) =>
      '''<!doctype html>
<html lang="${arabic ? 'ar' : 'en'}" dir="${arabic ? 'rtl' : 'ltr'}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><title>Laffa</title>
<link rel="stylesheet" href="/style.css"><link rel="icon" href="/icon.svg"></head><body class="login"><form method="post">
<h1>${_t('لفّة: المكتب', 'Laffa: the office')}</h1>
${wrong ? '<p class="warn">${_t('كلمة السر غلط.', 'Wrong password.')}</p>' : ''}
${_field(_t('كلمة السر', 'Password'), 'password', '', type: 'password', extra: 'autofocus autocomplete="current-password"', hint: _t('مكتوبة في الشاشة اللي شغّلت منها البرنامج أول مرة', 'It was printed where the program was first started'))}
<button>${_t('دخول', 'Sign in')}</button>
<p><a href="/lang/${arabic ? 'en' : 'ar'}">${arabic ? 'English' : 'عربي'}</a></p></form></body></html>''';

  String _today() {
    final records = _office.docs(day: _now, limit: 100000);
    int sum(String? repId, int Function(Doc) of) =>
        records.where((r) => repId == null || r.repId == repId).fold(0, (total, r) => total + of(r.doc));
    int sold(Doc d) => d is Sale ? d.total : 0;
    int back(Doc d) => d is GoodsReturn ? d.total : 0;
    int collected(Doc d) => d is Collection ? d.total : 0;
    final missing = _office.missingSheets();
    final flagged = records.where((r) => r.flags.isNotEmpty).toList();
    return _page(
      _t('النهارده', 'Today'),
      '''
<dl class="sums"><div><dt>${_t('مبيعات', 'Sales')}</dt><dd>${_m(sum(null, sold))}</dd></div>
<div><dt>${_t('مرتجعات', 'Returns')}</dt><dd>${_m(sum(null, back))}</dd></div>
<div><dt>${_t('تحصيل', 'Collections')}</dt><dd>${_m(sum(null, collected))}</dd></div></dl>
<p class="note">${_t('الأرقام دي للورق اللي وصل المكتب. اللي لسه على موبايل من غير نت مش محسوب.', 'These are the receipts that reached the office. What is still on an offline phone is not counted.')}</p>
${missing.isEmpty ? '' : '<p class="warn">${_t('أرقام ناقصة من الدفاتر:', 'Numbers missing from the books:')} <bdi>${missing.join(_comma)}</bdi></p>'}
<h2>${_t('المندوبين', 'Reps')}</h2>
${_table([_t('المندوب', 'Rep'), _t('مبيعات', 'Sales'), _t('تحصيل', 'Collections'), _t('كاش لسه معاه', 'Cash still in hand'), _t('آخر اتصال', 'Last heard from')], [
        for (final r in _office.reps())
          ['<a href="/reps/${esc(r.rep.id)}">${esc(r.rep.name)}</a>', _m(sum(r.rep.id, sold)), _m(sum(r.rep.id, collected)), _m(r.cash), r.lastSeen == null ? _t('لسه ما دخلش', 'Not signed in yet') : _when(r.lastSeen!)],
      ], empty: _t('ابدأ بإضافة مندوب.', 'Start by adding a rep.'))}
${flagged.isEmpty ? '' : '<h2>${_t('محتاج مراجعة', 'Worth a look')}</h2>${_docTable(flagged)}'}
<h2>${_t('آخر الورق', 'Latest receipts')}</h2>
${_docTable(records.take(15).toList())}''',
    );
  }

  String _docs(Map<String, String> query) {
    final day = DateTime.tryParse(query['day'] ?? '');
    final kind = const ['sale', 'return', 'collection', 'close'].contains(query['kind']) ? query['kind'] : null;
    final repId = _repWith(query['rep'] ?? '')?.id;
    String option(String value, String text, String? chosen) =>
        '<option value="${esc(value)}"${value == (chosen ?? '') ? ' selected' : ''}>${esc(text)}</option>';
    return _page(
      _t('الورق', 'Receipts'),
      '''
<form class="row"><label>${_t('النوع', 'Kind')}<select name="kind">${option('', _t('الكل', 'All'), kind)}${option('sale', _t('بيع', 'Sales'), kind)}${option('collection', _t('تحصيل', 'Collections'), kind)}${option('return', _t('مرتجع', 'Returns'), kind)}${option('close', _t('تقفيل يوم', 'Day closes'), kind)}</select></label>
<label>${_t('المندوب', 'Rep')}<select name="rep">${option('', _t('الكل', 'All'), repId)}${_office.reps().map((r) => option(r.rep.id, r.rep.name, repId)).join()}</select></label>
${_field(_t('اليوم', 'Day'), 'day', query['day'] ?? '', type: 'date')}<button>${_t('عرض', 'Show')}</button></form>
${_docTable(_office.docs(kind: kind, repId: repId, day: day))}''',
      at: 'docs',
    );
  }

  String _doc(Record record) {
    final doc = record.doc;
    final top =
        '<p>${_t('المندوب', 'Rep')}: ${_repName(record.repId)} · ${_when(doc.at)} · '
        '${_t('وصل المكتب', 'Reached the office')} ${_when(record.receivedAt)}</p>${_flags(record.flags)}';
    String sums(List<(String, int)> rows) =>
        '<dl class="sums">${[for (final (name, value) in rows) '<div><dt>$name</dt><dd>${_m(value)}</dd></div>'].join()}</dl>';
    String lines(List<Line> lines) => _table(
      [_t('الصنف', 'Item'), _t('الكمية', 'Quantity'), _t('المبلغ', 'Amount'), ''],
      [
        for (final l in lines)
          [
            esc(l.name),
            [if (l.cartons > 0) '<bdi>${l.cartons}</bdi> ${_t('كرتونة', 'ctn')}', if (l.pieces > 0) '<bdi>${l.pieces}</bdi> ${_t('قطعة', 'pcs')}'].join(' + '),
            _m(l.total),
            l.damaged ? _t('تالف', 'Damaged') : '',
          ],
      ],
      empty: '',
    );
    final body = switch (doc) {
      Sale() =>
        '<h2>${esc(doc.customerName)}</h2>${lines(doc.lines)}${sums([(_t('المجموع', 'Subtotal'), doc.subtotal), (_t('خصم', 'Discount'), doc.discount), (_t('الصافي', 'Total'), doc.total), (_t('مدفوع كاش', 'Paid in cash'), doc.paid), (_t('الحساب بعد الإيصال', 'Balance on the receipt'), doc.balanceAfter)])}',
      GoodsReturn() =>
        '<h2>${esc(doc.customerName)}</h2>${lines(doc.lines)}${sums([(_t('قيمة المرتجع', 'Value'), doc.total), (_t('اتردّ كاش', 'Refunded in cash'), doc.refunded), (_t('الحساب بعد الإيصال', 'Balance on the receipt'), doc.balanceAfter)])}',
      Collection() =>
        '<h2>${esc(doc.customerName)}</h2>${sums([(_t('المبلغ', 'Amount'), doc.amount), (_t('الحساب بعد الإيصال', 'Balance on the receipt'), doc.balanceAfter)])}',
      DayClose() =>
        '${sums([(_t('مبيعات كاش', 'Cash sales'), doc.cashSales), (_t('تحصيل', 'Collections'), doc.collected), (_t('اتردّ للعملاء', 'Refunds'), doc.refunded), (_t('المفروض', 'Expected cash'), doc.expectedCash), (_t('المعدود', 'Counted cash'), doc.countedCash), (_t('الفرق', 'Difference'), doc.cashDifference)])}'
            '${_table([_t('الصنف', 'Item'), _t('أول اليوم', 'Opening'), _t('تحميل', 'Loaded'), _t('مباع', 'Sold'), _t('مرتجع', 'Returned'), _t('المفروض', 'Expected'), _t('المعدود', 'Counted'), _t('الفرق', 'Difference'), _t('تالف', 'Damaged')], [
              for (final l in doc.lines)
                [
                  esc(l.name),
                  for (final n in [l.opening, l.loaded, l.sold, l.returned, l.expected, l.counted]) _pieces(n, l.perCarton),
                  l.difference == 0 ? '✓' : '<strong class="bad">${_pieces(l.difference, l.perCarton)}</strong>',
                  l.damaged == 0 && l.countedDamaged == 0 ? '' : '${_pieces(l.countedDamaged, l.perCarton)}${l.damagedDifference == 0 ? '' : ' <strong class="bad">(<bdi dir="ltr">${l.damagedDifference}</bdi>)</strong>'}',
                ],
            ], empty: _t('العربية كانت فاضية.', 'The van was empty.'))}',
    };
    // Isolated, or Arabic around it would turn 1-0045 into 0045-1
    return _page('${_kind(doc)} \u2066${doc.number}\u2069', '$top$body', at: 'docs');
  }

  String _products() => _page(
    _t('الأصناف', 'Products'),
    '<p><a class="button" href="/products/new">${_t('صنف جديد', 'New product')}</a></p>'
    '${_table([_t('الصنف', 'Product'), _t('في الكرتونة', 'Per carton'), _t('سعر القطعة', 'Piece price'), _t('سعر الكرتونة', 'Carton price'), ''], [
      for (final p in _office.products())
        ['<a href="/products/${esc(p.id)}">${esc(p.name)}</a>', '<bdi>${p.perCarton}</bdi>', _m(p.piecePrice), p.hasCartons ? _m(p.cartonPrice) : '', p.active ? '' : _t('متوقف', 'Stopped')],
    ], empty: _t('لسه مفيش أصناف.', 'No products yet.'))}',
    at: 'products',
  );

  String _product(Product? p) => _page(
    p?.name ?? _t('صنف جديد', 'New product'),
    '''<form method="post">${_field(_t('الاسم', 'Name'), 'name', p?.name ?? '', extra: 'required maxlength="200"')}
${_field(_t('عدد القطع في الكرتونة', 'Pieces in a carton'), 'perCarton', '${p?.perCarton ?? ''}', hint: _t('اكتب 1 لو بيتباع بالقطعة بس', 'Write 1 if it is sold only by the piece'), extra: 'required inputmode="numeric"')}
${_field(_t('سعر القطعة بالجنيه', 'Piece price in pounds'), 'piecePrice', p == null ? '' : formatPounds(p.piecePrice), extra: 'required inputmode="decimal"')}
${_field(_t('سعر الكرتونة بالجنيه', 'Carton price in pounds'), 'cartonPrice', p == null ? '' : formatPounds(p.cartonPrice), extra: 'inputmode="decimal"')}
<label class="check"><input type="checkbox" name="active"${p == null || p.active ? ' checked' : ''}> ${_t('بنبيعه دلوقتي', 'On sale now')}</label>
$_saveButton</form><p class="note">${_t('السعر الجديد بيوصل للمندوبين أول ما يبقى عندهم نت. الإيصالات القديمة ما بتتغيرش.', 'Reps get a new price the next time they have a connection. Old receipts do not change.')}</p>''',
    at: 'products',
  );

  static const _week = [6, 7, 1, 2, 3, 4, 5]; // Saturday first
  String _day(int weekday) => arabic
      ? const ['الاتنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة', 'السبت', 'الحد'][weekday - 1]
      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];

  String _customers() => _page(
    _t('العملاء', 'Customers'),
    '<p><a class="button" href="/customers/new">${_t('عميل جديد', 'New customer')}</a></p>'
    '${_table([_t('العميل', 'Customer'), _t('المندوب', 'Rep'), _t('أيام الزيارة', 'Visiting days'), _t('الترتيب', 'Order'), _t('عليه', 'Owes'), _t('حد الائتمان', 'Credit limit')], [
      for (final (:customer, :repId) in _office.customers())
        ['<a href="/customers/${esc(customer.id)}">${esc(customer.name)}</a><small>${esc(customer.address)}</small>', _repName(repId), _week.where(customer.visitedOn).map(_day).join(_comma), '<bdi>${customer.position}</bdi>', _m(customer.balance), customer.creditLimit == null ? _t('من غير حد', 'None') : _m(customer.creditLimit!)],
    ], empty: _t('لسه مفيش عملاء.', 'No customers yet.'))}',
    at: 'customers',
  );

  String _customer(({Customer customer, String? repId})? found) {
    final c = found?.customer;
    final id = c?.id;
    final adjustments = id == null ? const <({DateTime at, int amount, String note})>[] : _office.adjustments(id);
    return _page(
      c?.name ?? _t('عميل جديد', 'New customer'),
      '''${c == null ? '' : '<dl class="sums"><div><dt>${_t('عليه', 'Owes')}</dt><dd>${_m(c.balance)}</dd></div></dl>'}
<form method="post">${_field(_t('الاسم', 'Name'), 'name', c?.name ?? '', extra: 'required maxlength="200"')}
${_field(_t('العنوان', 'Address'), 'address', c?.address ?? '', hint: _t('بيفتح في الخريطة عند المندوب', 'It opens in the rep’s map'))}
${_field(_t('التليفون', 'Phone'), 'phone', c?.phone ?? '', extra: 'inputmode="tel" dir="ltr"')}
<label>${_t('المندوب', 'Rep')}<select name="rep"><option value="">${_t('من غير مندوب', 'No rep')}</option>${_office.reps().map((r) => '<option value="${esc(r.rep.id)}"${r.rep.id == found?.repId ? ' selected' : ''}>${esc(r.rep.name)}</option>').join()}</select></label>
<fieldset><legend>${_t('أيام الزيارة', 'Visiting days')}</legend>${_week.map((d) => '<label class="check"><input type="checkbox" name="day$d"${c != null && c.visitedOn(d) ? ' checked' : ''}> ${_day(d)}</label>').join()}</fieldset>
${_field(_t('ترتيبه في خط السير', 'Place in the route'), 'position', '${c?.position ?? ''}', extra: 'inputmode="numeric"')}
${_field(_t('حد الائتمان بالجنيه', 'Credit limit in pounds'), 'creditLimit', c?.creditLimit == null ? '' : formatPounds(c!.creditLimit!), hint: _t('0 يعني كاش بس. فاضي يعني من غير حد', '0 means cash only. Empty means no limit'), extra: 'inputmode="decimal"')}
${c == null ? _field(_t('عليه كام دلوقتي', 'Owes now'), 'balance', '', hint: _t('بالجنيه. سيبه فاضي لو مفيش', 'In pounds. Leave it empty for nothing'), extra: 'inputmode="decimal"') : ''}
$_saveButton</form>
${id == null ? '' : '''<h2>${_t('تعديل الحساب', 'Change the balance')}</h2>
<p class="note">${_t('لدفعة في المكتب أو لتصليح غلطة. بيتسجل ومش بيتمسح.', 'For a payment at the office, or to put a mistake right. It stays on record.')}</p>
<form method="post" action="/adjust/${esc(id)}" class="row"><label>${_t('العميل', 'The customer')}<select name="way"><option value="less">${_t('عليه أقل', 'owes less')}</option><option value="more">${_t('عليه أكتر', 'owes more')}</option></select></label>
${_field(_t('المبلغ', 'Amount'), 'amount', '', extra: 'required inputmode="decimal"')}${_field(_t('السبب', 'Reason'), 'note', '', extra: 'required')}$_saveButton</form>
${adjustments.isEmpty ? '' : _table([_t('الوقت', 'Time'), _t('التغيير', 'Change'), _t('السبب', 'Reason')], [for (final a in adjustments) [_when(a.at), _m(a.amount), esc(a.note)]], empty: '')}
<h2>${_t('ورق العميل', 'Receipts')}</h2>${_docTable(_office.docs(customerId: id))}'''}''',
      at: 'customers',
    );
  }

  String _reps() => _page(
    _t('المندوبين والعربيات', 'Reps and vans'),
    '<p><a class="button" href="/reps/new">${_t('مندوب جديد', 'New rep')}</a></p>'
    '${_table([_t('المندوب', 'Rep'), _t('الدفتر', 'Book'), _t('حد الخصم', 'Discount limit'), _t('كاش لسه معاه', 'Cash still in hand'), _t('آخر اتصال', 'Last heard from'), ''], [
      for (final r in _office.reps())
        ['<a href="/reps/${esc(r.rep.id)}">${esc(r.rep.name)}</a>', r.book == null ? '' : '<bdi class="serial">${r.book}</bdi>', '<bdi>${formatPounds(r.rep.discountLimit)}%</bdi>', _m(r.cash), r.lastSeen == null ? '' : _when(r.lastSeen!), '<a class="button" href="/load/${esc(r.rep.id)}">${_t('حمّل العربية', 'Load the van')}</a>'],
    ], empty: _t('لسه مفيش مندوبين.', 'No reps yet.'))}',
    at: 'reps',
  );

  String _rep(Rep? rep) => _page(
    rep?.name ?? _t('مندوب جديد', 'New rep'),
    '''<form method="post">${_field(_t('الاسم', 'Name'), 'name', rep?.name ?? '', extra: 'required maxlength="200"')}
${_field(_t('أكبر خصم يقدر يعمله %', 'Largest discount %'), 'discount', rep == null ? '' : formatPounds(rep.discountLimit), extra: 'inputmode="decimal"')}$_saveButton</form>
${rep == null ? '' : '''<h2>${_t('كود الدخول', 'Sign-in code')}</h2>
<p class="note">${_t('كل كود بيشتغل على موبايل واحد وبياخد دفتر إيصالات جديد. لو المندوب بيغيّر موبايله، خليه يبعت كل الورق من القديم الأول.', 'Each code works on one phone, which gets a new receipt book. If the rep is changing phones, send everything from the old one first.')}</p>
<form method="post" action="/code/${esc(rep.id)}"><button>${_t('اعمل كود جديد', 'Make a new code')}</button></form>
<h2>${_t('العربية', 'The van')}</h2><p><a class="button" href="/load/${esc(rep.id)}">${_t('حمّل العربية', 'Load the van')}</a></p>
<h2>${_t('آخر الورق', 'Latest receipts')}</h2>${_docTable(_office.docs(repId: rep.id, limit: 30))}'''}''',
    at: 'reps',
  );

  String _code(Rep rep, String code) => _page(
    _t('كود ${rep.name}', 'Code for ${rep.name}'),
    '<p class="code serial"><bdi>${code.substring(0, 4)} ${code.substring(4)}</bdi></p>'
    '<p>${_t('الكود بيظهر مرة واحدة. اديه للمندوب مع عنوان السيرفر.', 'This is shown once. Give it to the rep with the address of this server.')}</p>'
    '<p><a href="/reps/${esc(rep.id)}">${_t('رجوع للمندوب', 'Back to the rep')}</a></p>',
    at: 'reps',
  );

  String _load(Rep rep) {
    final van = _office.van(rep.id);
    final products = _office.products().where((p) => p.active || van.goodOf(p.id) != 0).toList();
    final names = {for (final p in _office.products()) p.id: p};
    return _page(
      _t('تحميل عربية ${rep.name}', 'Load the van of ${rep.name}'),
      '''<p class="note">${_t('التحميل بيوصل الموبايل لما يبقى فيه نت، فخليه يفتح التطبيق قبل ما يتحرك. الغلطة بتتصلح بتحميل تاني بالسالب.', 'The load reaches the phone when it has a connection, so open the app before leaving. Correct a mistake with another load below zero.')}</p>
<form method="post">${_table([_t('الصنف', 'Product'), _t('في العربية', 'In the van'), _t('كراتين', 'Cartons'), _t('قطع', 'Pieces')], [
        for (final p in products)
          [esc(p.name), _pieces(van.goodOf(p.id), p.perCarton), p.hasCartons ? '<input class="count" inputmode="numeric" name="c-${esc(p.id)}" aria-label="${esc(p.name)}: ${_t('كراتين', 'cartons')}">' : '', '<input class="count" inputmode="numeric" name="p-${esc(p.id)}" aria-label="${esc(p.name)}: ${_t('قطع', 'pieces')}">'],
      ], empty: _t('ضيف أصناف الأول.', 'Add products first.'))}
<button>${_t('حمّل', 'Load')}</button></form>
<h2>${_t('آخر التحميلات', 'Latest loads')}</h2>
${_table([_t('الوقت', 'Time'), _t('الأصناف', 'Goods')], [
        for (final load in _office.loads(rep.id))
          [_when(load.at), load.pieces.entries.map((e) => '${esc(names[e.key]?.name ?? e.key)}: ${_pieces(e.value, names[e.key]?.perCarton ?? 1)}').join('<br>')],
      ], empty: _t('لسه مفيش تحميلات.', 'No loads yet.'))}''',
      at: 'reps',
    );
  }

  String _settings() => _page(
    _t('الإعدادات', 'Settings'),
    '''<form method="post">${_field(_t('اسم الشركة على الإيصال', 'Company name on receipts'), 'name', _office.company.name, extra: 'required maxlength="200"')}
${_field(_t('تليفون الشركة', 'Company phone'), 'phone', _office.company.phone, extra: 'dir="ltr"')}$_saveButton</form>
<h2>${_t('كلمة السر', 'Password')}</h2>
<form method="post" action="/password">${_field(_t('الحالية', 'Current'), 'now', '', type: 'password', extra: 'required autocomplete="current-password"')}
${_field(_t('الجديدة', 'New'), 'next', '', type: 'password', extra: 'required minlength="8" autocomplete="new-password"')}
<button>${_t('غيّر كلمة السر', 'Change the password')}</button></form><p><a href="/logout">${_t('خروج', 'Sign out')}</a></p>''',
    at: 'settings',
  );
}

class _Wrong implements Exception {
  _Wrong(this.why);
  final String why;
}

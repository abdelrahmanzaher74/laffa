import 'package:laffa_core/laffa_core.dart';
import 'package:test/test.dart';

void main() {
  test('https works anywhere, plain http only inside a local network', () {
    String? at(String typed) => officeAddress(typed)?.toString();
    expect(at('office.example.com'), 'https://office.example.com');
    expect(at('https://office.example.com/laffa/'), 'https://office.example.com/laffa');
    expect(at('192.168.1.20:8080'), 'http://192.168.1.20:8080');
    expect(at('10.0.2.2:8080'), 'http://10.0.2.2:8080');
    expect(at('http://172.16.0.5'), 'http://172.16.0.5');
    expect(at('shop.local:8080'), 'http://shop.local:8080');
    expect(at('http://office.example.com'), isNull);
    expect(at('http://172.32.0.5'), isNull);
    expect(at('http://8.8.8.8'), isNull);
    expect(at('ftp://10.0.0.1'), isNull);
    expect(at('http://10.evil.com'), isNull);
    expect(at('https://user:pass@office.example.com'), isNull);
    expect(at('two words'), isNull);
    expect(at(''), isNull);
  });

  test('visiting days', () {
    const c = Customer(id: 'c', name: 'Shop', days: 1 | 64); // Monday and Sunday
    expect([for (var day = 1; day <= 7; day++) c.visitedOn(day)], [true, false, false, false, false, false, true]);
  });

  test('the demo company is complete in both languages', () {
    for (final arabic in [true, false]) {
      final demo = DemoCompany(arabic: arabic);
      final ids = demo.products.map((p) => p.id).toSet();
      expect(demo.load.keys.toSet(), ids);
      for (final p in demo.products.where((p) => p.hasCartons)) {
        expect(p.cartonPrice, lessThanOrEqualTo(p.piecePrice * p.perCarton), reason: p.name);
      }
      expect(demo.customers.map((c) => c.phone), everyElement(startsWith('014')));
      expect(demo.customers.where((c) => c.visitedOn(3)), hasLength(7));
    }
  });
}
